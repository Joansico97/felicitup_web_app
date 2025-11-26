import 'package:felicitup_web_app/features/features.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:felicitup_web_app/injection/injection_container.dart'
    as injection;

part 'router_paths.dart';
part 'router_handler.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> homeNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> detailsFelicitupNavigatorKey =
    GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> detailsPastFelicitupNavigatorKey =
    GlobalKey<NavigatorState>();

class CustomRouter {
  static final _router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouterPaths.init,
    redirect: (context, state) {
      if (!RouterPaths().noAuthenticated.contains(state.matchedLocation)) {
        if (FirebaseAuth.instance.currentUser == null) {
          return RouterPaths.init;
        } else {
          return null;
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RouterPaths.init,
        pageBuilder: _initHandler,
        parentNavigatorKey: rootNavigatorKey,
      ),
    ],
  );

  GoRouter get router => _router;
}
