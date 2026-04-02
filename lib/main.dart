import 'package:flutter/material.dart';
import 'UI/myapp.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://eefholwlqjspnmvnwzyd.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVlZmhvbHdscWpzcG5tdm53enlkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzUwODc5MTksImV4cCI6MjA5MDY2MzkxOX0.e7pIxHU2B7ZbNjAGFC5_ilhex_ZCD2spd1Cs4ddlfTU',
  );

  runApp(const TD2App());
}
