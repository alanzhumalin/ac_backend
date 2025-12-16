import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/formatter/phone_formatter.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/core/validators/validate_phone.dart';
import 'package:acoustics/core/widgets/custom_button.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_event.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_state.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

@RoutePage()
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isObscured = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Padding(
          padding: paddingScreen,
          child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Acoustics.kz',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  sizedBoxV2,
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
                  TextFormField(
                    controller: _passwordController,
                    cursorErrorColor: Colors.blue,
                    cursorColor: Colors.blue,
                    decoration: InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 14, horizontal: 18),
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
                      if (value == null || value.isEmpty || value.length < 8) {
                        return "Введите корректный пароль";
                      }
                      return null;
                    },
                  ),
                  sizedBox,
                  BlocConsumer<AuthBloc, AuthState>(listener: (context, state) {
                    if (state is AuthError) {
                      final err = state.message;
                      Future.microtask(() {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Ошибка: $err")),
                        );
                      });
                    }

                    if (state is AuthSuccessful) {
                      context.router.replaceAll([const MainShellRoute()]);
                    }
                  }, builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom().copyWith(
                          backgroundColor: WidgetStateProperty.all(Colors.blue),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            final phone =
                                "+7${phoneMaskFormatter.getUnmaskedText()}";

                            context.read<AuthBloc>().add(LoginRequest(
                                password: _passwordController.text,
                                phoneNumber: phone));
                          }
                        },
                        child: (state is AuthLoading)
                            ? LoadingAnimationWidget.staggeredDotsWave(
                                color: Colors.white,
                                size: 15,
                              )
                            : Text(
                                "Войти",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    );
                  }),
                  SizedBox(
                    height: 5,
                  ),
                  CustomButton(
                      function: () {
                        context.pushRoute(const RegisterRoute());
                      },
                      title: "Регистрация",
                      color: Color.fromARGB(255, 6, 211, 54))
                ],
              )),
        ),
      ),
    );
  }
}
