import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_bloc.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_state.dart';
import 'package:acoustics/feature/request/presentation/widgets/custom_request_card.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class RequestPage extends StatelessWidget {
  const RequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(
            'Мои заявки',
            style: textStyleAppbar,
          ),
          forceMaterialTransparency: true,
        ),
        body: BlocBuilder<RequestBloc, RequestState>(builder: (context, state) {
          if (state is RequestLoading) {
            return loading;
          }

          if (state is RequestError) {
            return Center(child: Text("Ошибка: ${state.msg}"));
          }

          if (state is RequestLoaded) {
            final requests = state.req;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: requests == null
                  ? const Center(child: Text("У вас нету заявок"))
                  : ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        return CustomRequestCard(
                          itemModel: request.items,
                          address: request.address,
                          status: request.status,
                          total: request.total,
                        );
                      },
                    ),
            );
          }

          return const Center(child: Text("Нет данных"));
        }));
  }
}
