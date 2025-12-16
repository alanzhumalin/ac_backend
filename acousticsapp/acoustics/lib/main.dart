import 'package:acoustics/app_entry_point.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_bloc.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_event.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_bloc.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_event.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_bloc.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_bloc.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_event.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_bloc.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_event.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_bloc.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_event.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_bloc.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_bloc.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:acoustics/core/cubit/theme_cubit.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');

  await setupDependencies();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => getIt<AuthBloc>()),
        BlocProvider(create: (_) => getIt<ProfileBloc>()..add(LoadProfile())),
        BlocProvider(
            create: (_) => getIt<CategoryBloc>()..add(LoadCategories())),
        BlocProvider(create: (_) => getIt<CategoryProductBloc>()),
        BlocProvider(create: (_) => getIt<RelatedProductBloc>()),
        BlocProvider(
            create: (_) =>
                getIt<ProductBloc>()..add(LoadProducts(page: 1, limit: 10))),
        BlocProvider(
          create: (_) => getIt<RequestBloc>()..add(LoadMyRequest()),
        ),
        BlocProvider(
          create: (_) => getIt<FavouriteBloc>()..add(LoadFavourites()),
        ),
        BlocProvider(
          create: (_) => getIt<CartBloc>()..add(LoadCart()),
        ),
      ],
      child: const AppEntryPoint(),
    ),
  );
}
