import '../domain/chat_model_descriptor.dart';
import '../domain/chat_provider.dart';
import 'local_model_provider.dart';

/// Builds a [ChatProvider] for a given [ChatModelDescriptor].
///
/// This is the single switchboard for model routing: picking a local model
/// yields the on-device provider, a remote model yields the API provider.
/// Adding another backend only means adding a new branch here and in DI.
class ProviderFactory {
  /// Creates a factory around [_localProvider]; `remoteProvider` is optional
  /// until a remote backend is wired (throws an [UnsupportedError] otherwise).
  ProviderFactory({required this._localProvider, this._remoteProvider});

  final LocalModelProvider _localProvider;
  final ChatProvider? _remoteProvider;

  /// Returns the provider that runs [descriptor]'s backend.
  ChatProvider forModel(ChatModelDescriptor descriptor) {
    if (descriptor is LocalChatModelDescriptor) {
      return _localProvider;
    }
    final remoteProvider = _remoteProvider;
    if (remoteProvider != null) {
      return remoteProvider;
    }
    throw UnsupportedError(
      'Remote chat provider is not implemented yet: ${descriptor.id}',
    );
  }
}
