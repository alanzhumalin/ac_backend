import 'package:acoustics/core/network/dio_client.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/core/storage/secure_storage_service.dart';
import 'package:acoustics/core/storage/shared_prefs.dart';
import 'package:acoustics/feature/auth/data/datasources/auth_remote_data_source.dart';
import 'package:acoustics/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:acoustics/feature/auth/domain/repositories/auth_repository.dart';
import 'package:acoustics/feature/auth/domain/usecases/login_usecase.dart';
import 'package:acoustics/feature/auth/domain/usecases/logout_usecase.dart';
import 'package:acoustics/feature/auth/domain/usecases/register_usecase.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/cart/data/datasources/cart_local_datasource.dart';
import 'package:acoustics/feature/cart/data/repositories/cart_repository_impl.dart';
import 'package:acoustics/feature/cart/domain/repositories/cart_repository.dart';
import 'package:acoustics/feature/cart/domain/usecases/add_cart_usecase.dart';
import 'package:acoustics/feature/cart/domain/usecases/get_all_cart_usecase.dart';
import 'package:acoustics/feature/cart/domain/usecases/remove_cart_usecase.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_bloc.dart';
import 'package:acoustics/feature/category/data/datasources/category_remote_datasource.dart';
import 'package:acoustics/feature/category/data/repositories/category_repository_impl.dart';
import 'package:acoustics/feature/category/domain/repositories/category_repository.dart';
import 'package:acoustics/feature/category/domain/usecases/get_all_categories_usecase.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_bloc.dart';
import 'package:acoustics/feature/category_product/data/datasources/category_product_remote_datasource.dart';
import 'package:acoustics/feature/category_product/data/repositories/category_product_repository_impl.dart';
import 'package:acoustics/feature/category_product/domain/repositories/category_product_repository.dart';
import 'package:acoustics/feature/category_product/domain/usecases/search_product_usecase.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_bloc.dart';
import 'package:acoustics/feature/city/data/datasources/city_remote_data_source.dart';
import 'package:acoustics/feature/city/data/repositories/city_repository_impl.dart';
import 'package:acoustics/feature/city/domain/repository/city_repository.dart';
import 'package:acoustics/feature/city/domain/usecases/create_city_usecase.dart';
import 'package:acoustics/feature/city/domain/usecases/delete_city_usecase.dart';
import 'package:acoustics/feature/city/domain/usecases/get_all_cities_usecase.dart';
import 'package:acoustics/feature/favourite/data/datasources/favourite_local_datasource.dart';
import 'package:acoustics/feature/favourite/data/repositories/favourite_repository_impl.dart';
import 'package:acoustics/feature/favourite/domain/repositories/favourite_repository.dart';
import 'package:acoustics/feature/favourite/domain/usecases/add_favourite_usecase.dart';
import 'package:acoustics/feature/favourite/domain/usecases/get_all_favourite_usecase.dart';
import 'package:acoustics/feature/favourite/domain/usecases/remove_favourite_usecase.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_bloc.dart';
import 'package:acoustics/feature/product/data/datasources/product_remote_datasource.dart';
import 'package:acoustics/feature/product/data/repositories/product_repository_impl.dart';
import 'package:acoustics/feature/product/domain/repositories/product_repository.dart';
import 'package:acoustics/feature/product/domain/usecases/get_all_products_usecase.dart';
import 'package:acoustics/feature/product/domain/usecases/increase_view_count_product.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_bloc.dart';
import 'package:acoustics/feature/profile/data/datasources/profile_remote_datasource.dart';
import 'package:acoustics/feature/profile/data/repositories/profile_repository_impl.dart';
import 'package:acoustics/feature/profile/domain/repositories/profile_repository.dart';
import 'package:acoustics/feature/profile/domain/usecases/change_password_usecase.dart';
import 'package:acoustics/feature/profile/domain/usecases/get_my_profile_usecase.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_bloc.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_bloc.dart';
import 'package:acoustics/feature/request/data/datasources/request_remote_datasource.dart';
import 'package:acoustics/feature/request/data/repositories/request_repository_impl.dart';
import 'package:acoustics/feature/request/domain/repositories/request_repository.dart';
import 'package:acoustics/feature/request/domain/usecases/create_request_usecase.dart';
import 'package:acoustics/feature/request/domain/usecases/get_my_request_usecase.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_bloc.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final prefsInstance = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPrefs>(SharedPrefs(prefsInstance));

  getIt.registerSingleton<Dio>(createDioClient());

  getIt.registerLazySingleton<CartLocalDatasource>(
      () => CartLocalDatasourceImpl());

  getIt.registerLazySingleton<FavouriteLocalDatasource>(
      () => FavouriteLocalDatasourceImpl());

  getIt.registerLazySingleton<RequestRemoteDatasource>(
      () => RequestRemoteDatasourceImpl());

  getIt.registerLazySingleton<ProductRemoteDatasource>(
      () => ProductRemoteDatasourceImpl());

  getIt.registerLazySingleton<CategoryProductRemoteDatasource>(
      () => CategoryProductRemoteDatasourceImpl());
  getIt.registerLazySingleton<FavouriteRepository>(() =>
      FavouriteRepositoryImpl(
          favouriteLocalDatasource: getIt<FavouriteLocalDatasource>()));
  getIt.registerLazySingleton<CategoryProductRepository>(() =>
      CategoryProductRepositoryImpl(
          categoryProductRemoteDatasource:
              getIt<CategoryProductRemoteDatasource>()));
  getIt.registerLazySingleton<RequestRepository>(() => RequestRepositoryImpl(
      remoteDatasource: getIt<RequestRemoteDatasource>()));
  getIt.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(
      productRemoteDatasource: getIt<ProductRemoteDatasource>()));
  getIt.registerLazySingleton(() =>
      GetAllProductsUsecase(productRepository: getIt<ProductRepository>()));
  getIt.registerLazySingleton<CartRepository>(() =>
      CartRepositoryImpl(cartLocalDatasource: getIt<CartLocalDatasource>()));
  getIt.registerLazySingleton(() =>
      IncreaseViewCountProduct(productRepository: getIt<ProductRepository>()));

  getIt.registerLazySingleton<CategoryRemoteDatasource>(
      () => CategoryRemoteDatasourceImpl());

  getIt.registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl(
      categoryRemoteDatasource: getIt<CategoryRemoteDatasource>()));
  getIt.registerLazySingleton(() =>
      GetAllCategoriesUsecase(categoryRepository: getIt<CategoryRepository>()));

  getIt.registerLazySingleton<ProfileRemoteDatasource>(
      () => ProfileRemoteDatasourceImpl());

  getIt.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(
      profileRemoteDatasource: getIt<ProfileRemoteDatasource>()));
  getIt.registerLazySingleton(
      () => GetMyProfileUsecase(profileRepository: getIt<ProfileRepository>()));

  getIt.registerLazySingleton(() =>
      ChangePasswordUsecase(profileRepository: getIt<ProfileRepository>()));

  getIt.registerLazySingleton<CityRemoteDataSource>(
      () => CityRemoteDataSourceImpl());
  getIt.registerLazySingleton<CityRepository>(
      () => CityRepositoryImpl(getIt<CityRemoteDataSource>()));

  getIt.registerLazySingleton(
      () => GetAllCitiesUsecase(getIt<CityRepository>()));

  getIt.registerLazySingleton(() => DeleteCityUsecase(getIt<CityRepository>()));

  getIt.registerLazySingleton(() => CreateCityUsecase(getIt<CityRepository>()));
  getIt.registerLazySingleton(
      () => CreateRequestUsecase(repository: getIt<RequestRepository>()));

  getIt.registerLazySingleton(() =>
      AddFavouriteUsecase(favouriteRepository: getIt<FavouriteRepository>()));

  getIt.registerLazySingleton(() => GetAllFavouriteUsecase(
      favouriteRepository: getIt<FavouriteRepository>()));

  getIt.registerLazySingleton(() => RemoveFavouriteUsecase(
      favouriteRepository: getIt<FavouriteRepository>()));

  getIt.registerLazySingleton(
      () => AddCartUsecase(cartRepository: getIt<CartRepository>()));

  getIt.registerLazySingleton(
      () => GetAllCartUsecase(cartRepository: getIt<CartRepository>()));

  getIt.registerLazySingleton(
      () => RemoveCartUsecase(cartRepository: getIt<CartRepository>()));

  getIt.registerLazySingleton(
      () => GetMyRequestUsecase(repository: getIt<RequestRepository>()));
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<SecureStorageService>(),
    ),
  );

  getIt.registerLazySingleton<LoginUsecase>(
    () => LoginUsecase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUsecase>(
    () => RegisterUsecase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
        loginUsecase: getIt<LoginUsecase>(),
        registerUsecase: getIt<RegisterUsecase>(),
        logOutUsecase: getIt<LogOutUsecase>()),
  );

  getIt.registerLazySingleton<ProfileBloc>(() => ProfileBloc(
      changePasswordUsecase: getIt<ChangePasswordUsecase>(),
      getMyProfileUsecase: getIt<GetMyProfileUsecase>()));

  getIt.registerLazySingleton<LogOutUsecase>(
    () => LogOutUsecase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ProductBloc>(() => ProductBloc(
      increaseViewCountProduct: getIt<IncreaseViewCountProduct>(),
      getAllProductsUsecase: getIt<GetAllProductsUsecase>()));

  getIt.registerLazySingleton<SearchProductUsecase>(() => SearchProductUsecase(
      categoryProductRepository: getIt<CategoryProductRepository>()));
  getIt.registerLazySingleton<CategoryProductBloc>(() =>
      CategoryProductBloc(searchProductUsecase: getIt<SearchProductUsecase>()));
  getIt.registerLazySingleton<CategoryBloc>(() =>
      CategoryBloc(getAllCategoriesUsecase: getIt<GetAllCategoriesUsecase>()));
  getIt.registerLazySingleton<RelatedProductBloc>(() =>
      RelatedProductBloc(searchProductUsecase: getIt<SearchProductUsecase>()));
  getIt.registerSingleton<SecureStorageService>(SecureStorageService());

  getIt.registerLazySingleton<RequestBloc>(() => RequestBloc(
      createRequestUsecase: getIt<CreateRequestUsecase>(),
      getMyRequestUsecase: getIt<GetMyRequestUsecase>()));

  getIt.registerLazySingleton<FavouriteBloc>(() => FavouriteBloc(
      addFavouriteUsecase: getIt<AddFavouriteUsecase>(),
      getAllFavouriteUsecase: getIt<GetAllFavouriteUsecase>(),
      removeFavouriteUsecase: getIt<RemoveFavouriteUsecase>()));

  getIt.registerLazySingleton<CartBloc>(() => CartBloc(
      addCartUsecase: getIt<AddCartUsecase>(),
      getAllCartUsecase: getIt<GetAllCartUsecase>(),
      removeCartUsecase: getIt<RemoveCartUsecase>()));

  getIt.registerSingleton<AppRouter>(AppRouter());
}
