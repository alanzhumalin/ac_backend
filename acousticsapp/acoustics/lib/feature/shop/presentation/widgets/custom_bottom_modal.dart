import 'package:acoustics/core/widgets/custom_button.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

// ignore: must_be_immutable
class CustomBottomModal extends StatelessWidget {
  CustomBottomModal(
      {super.key,
      required this.localSortBy,
      required this.localOrder,
      required this.localValues});
  String localSortBy;
  String localOrder;
  SfRangeValues localValues;

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setModalState) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Выбрать бренд",
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 5),
              DropdownMenu(width: double.infinity, dropdownMenuEntries: []),
              const SizedBox(height: 5),
              const Divider(height: 10),
              Text("Выбрать подкатегорию",
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 5),
              DropdownMenu(width: double.infinity, dropdownMenuEntries: []),
              const SizedBox(height: 5),
              const Divider(height: 10),
              Text("Сортировать по",
                  style: Theme.of(context).textTheme.titleMedium),
              RadioListTile(
                title: const Text("Цене"),
                activeColor: Colors.blue,
                value: 'price',
                groupValue: localSortBy,
                onChanged: (val) => setModalState(() => localSortBy = val!),
              ),
              RadioListTile(
                title: const Text("Популярности"),
                value: 'viewCount',
                groupValue: localSortBy,
                onChanged: (val) => setModalState(() => localSortBy = val!),
              ),
              const Divider(),
              Text("Порядок", style: Theme.of(context).textTheme.titleMedium),
              RadioListTile(
                title: const Text("По возрастанию"),
                value: 'asc',
                groupValue: localOrder,
                onChanged: (val) => setModalState(() => localOrder = val!),
              ),
              RadioListTile(
                title: const Text("По убыванию"),
                value: 'desc',
                groupValue: localOrder,
                onChanged: (val) => setModalState(() => localOrder = val!),
              ),
              Text(
                "Диапазон цены: ${localValues.start.toInt()} - ${localValues.end.toInt()} ₸",
              ),
              SfRangeSlider(
                activeColor: Colors.blue,
                min: 0.0,
                max: 100.0,
                values: localValues,
                showTicks: true,
                showLabels: true,
                enableTooltip: true,
                minorTicksPerInterval: 1,
                onChanged: (SfRangeValues values) {
                  setModalState(() => localValues = values);
                },
              ),
              const SizedBox(height: 16),
              CustomButton(
                function: () {
                  context.router.pop({
                    'sort_by': localSortBy,
                    'order': localOrder,
                    'min_price': localValues.start.toStringAsFixed(0),
                    'max_price': localValues.end.toStringAsFixed(0),
                  });
                },
                title: "Применить",
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
