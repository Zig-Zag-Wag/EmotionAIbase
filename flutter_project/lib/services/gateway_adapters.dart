import 'package:foundation/foundation.dart';

import 'gateway_ports.dart';

/// Derives from LocalAdapters so the runtime's `is LocalAdapters` check keeps
/// working. Only reply generation and audio output are remote; ASR and every
/// data port stay local.
final class GatewayAdapters extends LocalAdapters {
  // Explicit super invocation is required to inject the two remote ports.
  // ignore: use_super_parameters
  GatewayAdapters(
    StorageService storage, {
    required String baseUrl,
    required String token,
    AudioInputPort? audioInput,
  }) : super(
          storage,
          audioInput: audioInput,
          audioOutput: GatewayAudioOutputPort(
            baseUrl: baseUrl,
            token: token,
          ),
          replyGenerator: GatewayReplyGeneratorPort(
            baseUrl: baseUrl,
            token: token,
            fallback: const LocalReplyGeneratorPort(),
          ),
        );
}
