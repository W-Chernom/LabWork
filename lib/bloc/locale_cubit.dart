import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/local_book_repository.dart';

class LocaleCubit extends Cubit<Locale> {
  final ILocalBookRepository _localRepository;

  LocaleCubit({
    required ILocalBookRepository localRepository,
    Locale initialLocale = const Locale('ru'),
  })  : _localRepository = localRepository,
        super(initialLocale);

  Future<void> toggleLocale() async {
    final nextCode = state.languageCode == 'ru' ? 'en' : 'ru';
    emit(Locale(nextCode));
    await _localRepository.saveLocale(nextCode);
  }
}