import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/widgets/custom_alert_dialog.dart';
import 'package:acoustics/core/widgets/custom_button.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _previousPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _newAcceptController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          forceMaterialTransparency: true,
          title: Text(
            'Изменить пароль',
            style: textStyleAppbar,
          ),
        ),
        body: Padding(
          padding: paddingScreen,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Введите предыдущий пароль',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                sizedBox,
                TextFormField(
                  controller: _previousPasswordController,
                  cursorErrorColor: Colors.blue,
                  cursorColor: Colors.blue,
                  decoration: InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    hintText: "Предыдущий пароль",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Введите корректный пароль";
                    }
                    return null;
                  },
                ),
                sizedBox,
                Text(
                  'Введите новый пароль',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                sizedBox,
                TextFormField(
                  controller: _newPasswordController,
                  cursorErrorColor: Colors.blue,
                  cursorColor: Colors.blue,
                  decoration: InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    hintText: "Новый пароль",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Введите корректный пароль";
                    }
                    return null;
                  },
                ),
                sizedBox,
                Text(
                  'Подтвердите пароль',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                sizedBox,
                TextFormField(
                  controller: _newAcceptController,
                  cursorErrorColor: Colors.blue,
                  cursorColor: Colors.blue,
                  decoration: InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    hintText: "Подтвердите пароль",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Введите корректный пароль";
                    }
                    return null;
                  },
                ),
                sizedBox,
                CustomButton(
                    function: () {
                      if (_formKey.currentState!.validate() &&
                          (_newPasswordController.text ==
                              _newAcceptController.text)) {
                        context.pop();
                      } else {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return CustomAlertDialog(
                              contextOf: context,
                              title: 'Ошибка',
                              message:
                                  'Пароли не совпадают или есть пустые поля.',
                            );
                          },
                        );
                      }
                    },
                    title: "Изменить",
                    color: Colors.blue)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
