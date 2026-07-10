import 'dart:async';

import 'package:paramedic_triage_intake/domain/services/connectivity_service.dart';

class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService({bool initiallyConnected = true})
      : _isConnected = initiallyConnected;

  bool _isConnected;
  final _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  Future<bool> get isConnected async => _isConnected;

  void setConnected(bool value) {
    _isConnected = value;
    _controller.add(value);
  }

  void dispose() {
    _controller.close();
  }
}
