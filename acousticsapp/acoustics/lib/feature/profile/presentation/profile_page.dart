import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_event.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_bloc.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_state.dart';
import 'package:acoustics/feature/profile/presentation/widgets/custom_alert_exit_dialog.dart';
import 'package:acoustics/feature/profile/presentation/widgets/custom_circle_avatar.dart';
import 'package:acoustics/feature/profile/presentation/widgets/custom_list_tile.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

@RoutePage()
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: Text(
          'Профиль',
          style: textStyleAppbar,
        ),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.userModel;
          return Padding(
            padding: paddingScreen,
            child: Column(
              children: [
                Center(
                    child: CustomCircleAvatar(
                        text: "${user.name[0]}${user.surname[0]}")),
                sizedBox,
                Text(
                  "${user.name} ${user.surname}",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                sizedBoxV3,
                Text(
                  user.phone,
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: const Color.fromARGB(255, 227, 227, 227),
                      fontWeight: FontWeight.w400),
                ),
                sizedBox,
                CustomListTile(
                  function: () {
                    context.pushRoute(const MyInfoRoute());
                  },
                  title: "Мои данные",
                ),
                CustomListTile(
                  function: () {
                    context.pushRoute(const ChangePasswordRoute());
                  },
                  title: "Изменить пароль",
                ),
                CustomListTile(
                  function: () {
                    showDialog(
                        context: context,
                        builder: (builder) {
                          return CustomAlertExitDialog(
                              function: () {
                                context.read<AuthBloc>().add(LogOut());
                                context.router.replaceAll([const LoginRoute()]);
                              },
                              context: context,
                              content: "Выйти с аккаунта?",
                              title: "Выход");
                        });
                  },
                  title: "Выйти",
                ),
              ],
            ),
          );
        }
        if (state is ProfileLoading) {
          return LoadingAnimationWidget.staggeredDotsWave(
            color: Colors.blue,
            size: 30,
          );
        }

        return Center(
          child: Text("Ошибка нету данных"),
        );
      }),
      endDrawer: Drawer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              DrawerHeader(child: Text("INFORMATION")),
              CustomListTile(
                function: () {
                  context.pop();
                  context.pushRoute(const ProjectRoute());
                },
                title: "Наши проекты",
              ),
              ElevatedButton(
                onPressed: () {
                  context.read<AuthBloc>().add(LogOut());
                },
                child: Text('Logout'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
