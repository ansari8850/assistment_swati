import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'core/app_theme.dart';
import 'data/datasources/fuel_remote_datasource.dart';
import 'data/repositories/fuel_repository_impl.dart';
import 'presentation/bloc/fuel_bloc.dart';
import 'presentation/pages/fuel_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final httpClient = http.Client();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(MyApp(httpClient: httpClient));
}

class MyApp extends StatelessWidget {
  final http.Client httpClient;

  const MyApp({super.key, required this.httpClient});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fuel Prices',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: BlocProvider(
        create: (context) => FuelBloc(
          repository: FuelRepositoryImpl(
            remoteDataSource: FuelRemoteDataSourceImpl(
              client: httpClient,
            ),
          ),
        ),
        child: const FuelPage(),
      ),
    );
  }
}
