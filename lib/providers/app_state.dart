// providers\app_state.dart

import 'package:flutter/material.dart';
import '../models/profile.dart';

// Everything moved to Cubits. Only the active profile copy is left and the
// whole class is deleted in the next commit together with provider.
class AppState extends ChangeNotifier {
  Profile _activeProfile;

  AppState(this._activeProfile);

  Profile get activeProfile => _activeProfile;

  void setActiveProfile(Profile profile) {
    _activeProfile = profile;
    notifyListeners();
  }
}
