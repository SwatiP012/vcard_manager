import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:vcard_project/models/contact_model.dart';
import 'package:vcard_project/pages/people/contacts_details_page.dart';
import 'package:vcard_project/pages/people/form_page.dart';
import 'package:vcard_project/providers/contact_provider.dart';

import 'package:vcard_project/models/task_model.dart';
import 'package:vcard_project/providers/task_provider.dart';
import 'package:vcard_project/pages/task/task_create_page.dart';
import 'package:vcard_project/pages/task/task_details_page.dart';

import 'package:vcard_project/pages/main_navigation_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ContactProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Dalil CRM Demo',
      routerConfig: _routes,
      builder: EasyLoading.init(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
    );
  }

  final _routes = GoRouter(
    debugLogDiagnostics: true,

    initialLocation: MainNavigationPage.routeName,

    routes: [
      GoRoute(
        name: MainNavigationPage.routeName,
        path: MainNavigationPage.routeName,
        builder: (context, state) => const MainNavigationPage(),
        routes: [
          GoRoute(
            name: ContactDetailsPage.routeName,
            path: ContactDetailsPage.routeName,
            builder: (context, state) {
              final extra = state.extra;

              if (extra == null || extra is! int) {
                return const Scaffold(
                  body: Center(child: Text("Invalid Contact ID")),
                );
              }

              return ContactDetailsPage(id: extra);
            },
          ),

          GoRoute(
            name: FormPage.routeName,
            path: FormPage.routeName,
            builder: (context, state) {
              final extra = state.extra;

              if (extra == null || extra is! ContactModel) {
                return FormPage(
                  contactModel: ContactModel(
                    name: "",
                    mobile: "",
                    email: "",
                    address: "",
                    company: "",
                    designation: "",
                    website: "",
                    image: "",
                  ),
                );
              }

              return FormPage(contactModel: extra);
            },
          ),

          
          GoRoute(
            name: TaskCreatePage.routeName,
            path: TaskCreatePage.routeName,
            builder: (context, state) => const TaskCreatePage(),
          ),

          GoRoute(
            name: TaskDetailsPage.routeName,
            path: TaskDetailsPage.routeName,
            builder: (context, state) {
              final extra = state.extra;

              if (extra == null || extra is! TaskModel) {
                return const Scaffold(
                  body: Center(child: Text("Invalid Task Data")),
                );
              }

              return TaskDetailsPage(task: extra);
            },
          ),
        ],
      ),
    ],
  );
}
