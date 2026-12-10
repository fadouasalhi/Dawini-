import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  idle,
  loading,
  loaded,
  denied,
  deniedForever,
  serviceDisabled,
  failed,
}

class LocationState {
  const LocationState({
    this.status = LocationStatus.idle,
    this.position,
  });

  final LocationStatus status;
  final Position? position;
}

class LocationCubit extends Cubit<LocationState> {
  LocationCubit() : super(const LocationState());

  Future<void> requestCurrentLocation() async {
    emit(const LocationState(status: LocationStatus.loading));
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        emit(const LocationState(status: LocationStatus.serviceDisabled));
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        emit(const LocationState(status: LocationStatus.denied));
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        emit(const LocationState(status: LocationStatus.deniedForever));
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      emit(LocationState(status: LocationStatus.loaded, position: position));
    } on LocationServiceDisabledException {
      emit(const LocationState(status: LocationStatus.serviceDisabled));
    } on PermissionDeniedException {
      emit(const LocationState(status: LocationStatus.denied));
    } on TimeoutException {
      emit(const LocationState(status: LocationStatus.failed));
    } on PlatformException {
      emit(const LocationState(status: LocationStatus.failed));
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
