import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Add access to Supabase
import 'core/theme/app_colors.dart';
import 'core/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://nyxmagmuzwmyjychpjkc.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im55eG1hZ211endteWp5Y2hwamtjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgxNDM5OTgsImV4cCI6MjA4MzcxOTk5OH0.HTLIP4qppJSuiNNmQO5QPfExDEPji-mGmeko9LSyvlA',
  );

  runApp(const ProviderScope(child: FaithConnectApp()));
}

class FaithConnectApp extends ConsumerWidget {
  const FaithConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'FaithConnect',
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.deepBackground,
      ),
      debugShowCheckedModeBanner: false,
      routerConfig: goRouter,
    );
  }
}
