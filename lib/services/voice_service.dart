/// Voice engine boundary.
///
/// The production build connects this interface to the Agora RTC engine
/// (voice minutes are billed on the client's Agora account). Until the
/// client's Agora App ID is provided, [LocalVoiceService] manages room
/// voice state locally so every screen and rule works end-to-end; swapping
/// in the Agora implementation does not change any screen code.
abstract class VoiceService {
  Future<void> joinChannel(String roomId, String userId);
  Future<void> leaveChannel();
  Future<void> setMuted(bool muted);
  bool get isMuted;
  String? get currentRoomId;
}

class LocalVoiceService implements VoiceService {
  String? _roomId;
  bool _muted = false;

  @override
  Future<void> joinChannel(String roomId, String userId) async {
    _roomId = roomId;
    _muted = false;
  }

  @override
  Future<void> leaveChannel() async {
    _roomId = null;
  }

  @override
  Future<void> setMuted(bool muted) async {
    _muted = muted;
  }

  @override
  bool get isMuted => _muted;

  @override
  String? get currentRoomId => _roomId;
}
