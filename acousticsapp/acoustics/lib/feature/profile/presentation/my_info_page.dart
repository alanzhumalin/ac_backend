import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/formatter/data_formatter.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_bloc.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_state.dart';
import 'package:acoustics/feature/profile/presentation/widgets/custom_circle_avatar.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

@RoutePage()
class MyInfoPage extends StatelessWidget {
  const MyInfoPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Мои данные',
          style: textStyleAppbar,
        ),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoaded) {
            final user = state.userModel;
            return Padding(
              padding: paddingScreen,
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Center(
                        child: CustomCircleAvatar(
                            text: "${user.name[0]}${user.surname[0]}")),
                    sizedBoxV2,
                    Container(
                      padding: paddingScreen,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: const Color.fromARGB(255, 36, 36, 36)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ваше полное имя: ${user.name} ${user.surname}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Номер телефона: ${user.phone}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Статус: ${user.status}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Ваш город: ${user.city.name}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Аккаунт создан: ${formatDate(user.createdAt)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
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
        },
      ),
    );
  }
}
