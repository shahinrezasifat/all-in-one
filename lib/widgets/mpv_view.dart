import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../services/mpv_controller.dart';
import '../theme/app_palette.dart';

/// Hosts the libmpv native surface.
///
/// mpvExtended renders through libmpv's own `BaseMPVView`; on Flutter that view
/// is embedded as an Android platform view and all controls come from the
/// [MpvController] bridge.
class MpvVideoView extends StatefulWidget {
  const MpvVideoView({
    super.key,
    required this.controller,
    this.onCreated,
    this.aspect,
  });

  final MpvController controller;
  final VoidCallback? onCreated;

  /// Aspect ratio of the *surface itself* (width / height). When provided,
  /// mpv is told to fill it; when null, the video keeps its native aspect.
  /// Popup/mini players must leave this null so they are not forced to the
  /// phone's full-screen portrait aspect inside a small 16:9 box.
  final double? aspect;

  @override
  State<MpvVideoView> createState() => _MpvVideoViewState();
}

class _MpvVideoViewState extends State<MpvVideoView> {
  /// Flutter recreates a platform view whenever `creationParams` changes.
  /// The player rebuilds on every mpv event (~12/s), so building a fresh map
  /// on each build destroyed and re-initialised libmpv continuously — the app
  /// hung and the surface kept detaching. Cache the params by a stable key.
  Map<String, Object?>? _creationParams;
  String? _paramsKey;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'libmpv playback is only available on Android.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final p = context.palette;
    final roundedAspect = widget.aspect == null
        ? null
        : (widget.aspect! * 100).round() / 100.0;
    final key =
        '${p.videoScrim.toARGB32()}:${p.onVideoScrim.toARGB32()}:$roundedAspect';
    if (_creationParams == null || _paramsKey != key) {
      _paramsKey = key;
      _creationParams = <String, Object?>{
        'subBackColor':
            '#${p.videoScrim.withValues(alpha: .5).toARGB32().toRadixString(16).padLeft(8, '0')}',
        'subColor': '#${p.onVideoScrim.toARGB32().toRadixString(16).padLeft(8, '0')}',
        'aspect': roundedAspect,
      };
    }
    return PlatformViewLink(
      viewType: 'snaptube_pure/mpv_view',
      surfaceFactory: (context, controller) {
        return AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        );
      },
      onCreatePlatformView: (params) {
        return PlatformViewsService.initExpensiveAndroidView(
          id: params.id,
          viewType: 'snaptube_pure/mpv_view',
          layoutDirection: TextDirection.ltr,
          creationParams: _creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () {
            params.onFocusChanged(true);
          },
        )
          ..addOnPlatformViewCreatedListener((id) {
            params.onPlatformViewCreated(id);
            widget.controller.markReady();
            widget.onCreated?.call();
          })
          ..create();
      },
    );
  }
}
