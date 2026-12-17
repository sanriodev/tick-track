import 'package:ticktrack/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

enum ShoppingCategory {
  produce,
  bakery,
  dairy,
  meat,
  frozen,
  pantry,
  drinks,
  household,
  drugstore,
  other;

  String toJson() => name;

  static ShoppingCategory? fromJson(dynamic json) {
    if (json is String) {
      for (final value in ShoppingCategory.values) {
        if (value.name == json) {
          return value;
        }
      }
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
        ShoppingCategory.produce => l10n.categoryProduce,
        ShoppingCategory.bakery => l10n.categoryBakery,
        ShoppingCategory.dairy => l10n.categoryDairy,
        ShoppingCategory.meat => l10n.categoryMeat,
        ShoppingCategory.frozen => l10n.categoryFrozen,
        ShoppingCategory.pantry => l10n.categoryPantry,
        ShoppingCategory.drinks => l10n.categoryDrinks,
        ShoppingCategory.household => l10n.categoryHousehold,
        ShoppingCategory.drugstore => l10n.categoryDrugstore,
        ShoppingCategory.other => l10n.categoryOther,
      };

  IconData get icon => switch (this) {
        ShoppingCategory.produce => PhosphorIconsRegular.carrot,
        ShoppingCategory.bakery => PhosphorIconsRegular.bread,
        ShoppingCategory.dairy => PhosphorIconsRegular.drop,
        ShoppingCategory.meat => PhosphorIconsRegular.fish,
        ShoppingCategory.frozen => PhosphorIconsRegular.snowflake,
        ShoppingCategory.pantry => PhosphorIconsRegular.package,
        ShoppingCategory.drinks => PhosphorIconsRegular.wine,
        ShoppingCategory.household => PhosphorIconsRegular.house,
        ShoppingCategory.drugstore => PhosphorIconsRegular.firstAidKit,
        ShoppingCategory.other => PhosphorIconsRegular.dotsThree,
      };
}
