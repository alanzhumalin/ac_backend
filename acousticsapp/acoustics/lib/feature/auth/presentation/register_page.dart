import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/formatter/phone_formatter.dart';
import 'package:acoustics/core/validators/validate_phone.dart';
import 'package:acoustics/core/widgets/custom_text_form_field.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_event.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_state.dart';
import 'package:acoustics/feature/auth/presentation/widgets/custom_city_list_tile.dart';
import 'package:acoustics/feature/city/data/models/city_model.dart';
import 'package:acoustics/feature/city/domain/usecases/get_all_cities_usecase.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

@RoutePage()
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _phoneController = TextEditingController();
  final func = getIt<GetAllCitiesUsecase>();
  String? selectedCityName;

  final _passwordController = TextEditingController();
  bool isObscured = true;
  bool isAccepted = false;
  int cityID = -1;

  List<CityModel> cities = [];

  Future<void> getCities() async {
    try {
      final result = await func();
      if (!mounted) return;
      setState(() {
        cities = result;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ошибка при получении городов")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final heightOfScreen = MediaQuery.of(context).size.height;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          forceMaterialTransparency: true,
          title: Text('Регистрация', style: textStyleAppbar),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: paddingScreen,
            child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Введите имя',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    sizedBox,
                    CustomTextFormField(
                        controller: _nameController,
                        title: "Имя",
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Введите корректный имя";
                          }
                          return null;
                        }),
                    sizedBox,
                    Text(
                      'Введите фамилию',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    sizedBox,
                    CustomTextFormField(
                        controller: _surnameController,
                        title: "Фамилия",
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Введите корректный фамилия";
                          }
                          return null;
                        }),
                    sizedBox,
                    Text(
                      'Введите номер телефона',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    sizedBox,
                    TextFormField(
                      inputFormatters: [phoneMaskFormatter],
                      cursorErrorColor: Colors.blue,
                      cursorColor: Colors.blue,
                      decoration: InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                        prefixIconConstraints: BoxConstraints(),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 18),
                          child: Text(
                            "+7 ",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        hintText: '(700) 000 00 00',
                      ),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (!phoneMaskFormatter.isFill()) {
                          return "Введите номер полностью";
                        }
                        return validateKazakhstanPhone(
                            phoneMaskFormatter.getUnmaskedText());
                      },
                    ),
                    sizedBox,
                    Text(
                      'Выберите ваш город',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    sizedBox,
                    TextFormField(
                        style: TextStyle(color: Colors.white),
                        readOnly: true,
                        decoration: InputDecoration(
                          hintStyle: selectedCityName != null
                              ? TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)
                              : null,
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 14, horizontal: 18),
                          hintText: selectedCityName ?? "Город",
                        ),
                        onTap: () async {
                          await getCities();

                          if (!mounted) return;

                          final result =
                              await showModalBottomSheet<Map<String, int>>(
                            showDragHandle: false,
                            context: context,
                            builder: (context) {
                              return SizedBox(
                                height: heightOfScreen * 0.4,
                                child: Padding(
                                  padding: paddingScreen,
                                  child: Column(
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Text(
                                          'Выберите ваш город',
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      Expanded(
                                        child: ListView.builder(
                                          itemCount: cities.length,
                                          itemBuilder: (context, index) {
                                            return CustomCityListTile(
                                              title: cities[index].name,
                                              function: () {
                                                context.pop({'index': index});
                                              },
                                            );
                                          },
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          );

                          if (!mounted) return;

                          if (result != null && result.containsKey('index')) {
                            setState(() {
                              selectedCityName = cities[result['index']!].name;
                              cityID = cities[result['index']!].id;
                            });
                          }
                        }),
                    sizedBox,
                    Text(
                      'Введите пароль',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    sizedBox,
                    TextFormField(
                      style: TextStyle(color: Colors.white),
                      controller: _passwordController,
                      cursorErrorColor: Colors.blue,
                      cursorColor: Colors.blue,
                      decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 14, horizontal: 18),
                          hintText: "Пароль",
                          suffixIcon: GestureDetector(
                            onTap: () {
                              setState(() {
                                isObscured = !isObscured;
                              });
                            },
                            child: Icon(
                                color: Colors.white,
                                isObscured
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                          )),
                      obscureText: isObscured,
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            value.length < 8) {
                          return "Введите корректный пароль";
                        }
                        return null;
                      },
                    ),
                    sizedBox,
                    Row(
                      children: [
                        Checkbox(
                            activeColor: const Color.fromARGB(255, 5, 226, 13),
                            side: BorderSide(color: Colors.white, width: 2),
                            splashRadius: 0,
                            value: isAccepted,
                            onChanged: (s) {
                              setState(() {
                                isAccepted = !isAccepted;
                              });
                            }),
                        SizedBox(
                          width: 4,
                        ),
                        Text(
                          "Согласны с правилами приложения",
                          style: TextStyle(
                              decoration: TextDecoration.underline,
                              decorationStyle: TextDecorationStyle.solid,
                              decorationThickness: 2,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        )
                      ],
                    ),
                    BlocConsumer<AuthBloc, AuthState>(
                        listener: (context, state) {
                      if (state is AuthError) {
                        final err = state.message;
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Ошибка: $err")));
                      }
                    }, builder: (context, state) {
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom().copyWith(
                            backgroundColor:
                                WidgetStateProperty.all(Colors.blue),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate() &&
                                cityID != -1 &&
                                isAccepted) {
                              final phone =
                                  "+7${phoneMaskFormatter.getUnmaskedText()}";

                              context.read<AuthBloc>().add(RegisterRequest(
                                  cityID: cityID,
                                  name: _nameController.text,
                                  password: _passwordController.text,
                                  phoneNumber: phone,
                                  surname: _surnameController.text));
                            }
                          },
                          child: (state is AuthLoading)
                              ? LoadingAnimationWidget.staggeredDotsWave(
                                  color: Colors.white,
                                  size: 15,
                                )
                              : Text(
                                  "Создать аккаунт",
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      );
                    })
                  ],
                )),
          ),
        ),
      ),
    );
  }
}
