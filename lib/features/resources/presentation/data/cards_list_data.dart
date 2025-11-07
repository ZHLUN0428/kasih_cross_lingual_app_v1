// ignore_for_file: unused_local_variable

import 'package:easy_localization/easy_localization.dart';

typedef CardData = ({
  String title,
  String background,
  String category,
  bool isMenu,
});

List<CardData> getCardsListData(List<String> path) {
  if (path.isEmpty) { // lacking type ('phrases' or 'sentences')
    return [];
  }
  switch (path[0]) {
    case 'phrases':
      if (path.length <= 1) {
        return [
          (
          title: "RES_PHRASE_CARE".tr(),
          background: "assets/backgrounds/phrase_sentence_type/care.png",
          category: 'care',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_FOOD".tr(),
          background: "assets/backgrounds/phrase_sentence_type/food.png",
          category: 'food',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_CLOTH".tr(),
          background: "assets/backgrounds/phrase_sentence_type/cloth.png",
          category: 'cloth',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_LIVE".tr(),
          background: "assets/backgrounds/phrase_sentence_type/live.png",
          category: 'live',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_TRANSPORTATION".tr(),
          background: "assets/backgrounds/phrase_sentence_type/transportation.png",
          category: 'transportation',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_EDU".tr(),
          background: "assets/backgrounds/phrase_sentence_type/education.png",
          category: 'education',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_FUN".tr(),
          background: "assets/backgrounds/phrase_sentence_type/fun.png",
          category: 'fun',
          isMenu: true,
          ),
          (
          title: "RES_PHRASE_OTHER".tr(),
          background: "assets/backgrounds/phrase_sentence_type/other.png",
          category: 'other',
          isMenu: true,
          ),
        ];
      }
      switch (path[1]) {
        case 'care':
          return [
            (
            title: "RES_PHRASE_CARE_EQUIPMENT".tr(),
            background: "assets/backgrounds/phrase_background/care/medical_equipment.png",
            category: 'medical_equipment',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_CARE_BEHAVIOR".tr(),
            background: "assets/backgrounds/phrase_background/care/nursing_activity.png",
            category: 'behavior',
            isMenu: false,
            ),
          ];
        case 'food':
          return [
            (
            title: "RES_PHRASE_FOOD_NUT".tr(),
            background: "assets/backgrounds/phrase_background/food/nuts.png",
            category: 'nut',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_OIL".tr(),
            background: "assets/backgrounds/phrase_background/food/oils.png",
            category: 'oil',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_SEASONING".tr(),
            background: "assets/backgrounds/phrase_background/food/seasonings.png",
            category: 'seasoning',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_FRUIT".tr(),
            background: "assets/backgrounds/phrase_background/food/fruits.png",
            category: 'fruit',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_DAIRY".tr(),
            background: "assets/backgrounds/phrase_background/food/dairy.png",
            category: 'dairy',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_BEAN".tr(),
            background: "assets/backgrounds/phrase_background/food/Beans, fish, eggs and meat.png",
            category: 'meat',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_VEG".tr(),
            background: "assets/backgrounds/phrase_background/food/vegetables.png",
            category: 'vegetable',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_GRAIN".tr(),
            background: "assets/backgrounds/phrase_background/food/grains.png",
            category: 'grain',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FOOD_DRINK".tr(),
            background: "assets/backgrounds/phrase_background/food/beverages.png",
            category: 'drink',
            isMenu: false,
            ),
          ];
        case 'cloth':
          return [
            (
            title: "RES_PHRASE_CLOTH_CLOTHING".tr(),
            background: "assets/backgrounds/phrase_background/cloth/cloth.png",
            category: 'cloth',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_CLOTH_ACCESSORIES".tr(),
            background: "assets/backgrounds/phrase_background/cloth/accessories.png",
            category: 'accessory',
            isMenu: false,
            ),
          ];
        case 'live':
          return [
            (
            title: "RES_PHRASE_LIVE_FURNITURE".tr(),
            background: "assets/backgrounds/phrase_background/live/furniture.png",
            category: 'furniture',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_LIVE_SPACE".tr(),
            background: "assets/backgrounds/phrase_background/live/room.png",
            category: 'space',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_LIVE_HOUSEWARE".tr(),
            background: "assets/backgrounds/phrase_background/live/houseware.png",
            category: 'houseware',
            isMenu: false,
            ),
          ];
        case 'transportation':
          return [
            (
            title: "RES_PHRASE_TRANSPORTATION_TRAFFIC".tr(),
            background: "assets/backgrounds/phrase_background/transportation/transport.png",
            category: 'traffic_tool',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_TRANSPORTATION_TOOL".tr(),
            background: "assets/backgrounds/phrase_background/transportation/travel_supplies.png",
            category: 'supply',
            isMenu: false,
            ),
          ];
        case 'education':
          return [
            (
            title: "RES_PHRASE_EDU_TOOL".tr(),
            background: "assets/backgrounds/phrase_background/education/learning_tools.png",
            category: 'education_tool',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_EDU_MEASURE".tr(),
            background: "assets/backgrounds/phrase_background/education/educational facilities.png",
            category: 'education_measure',
            isMenu: false,
            ),
          ];
        case 'fun':
          return [
            (
            title: "RES_PHRASE_FUN_ENTERTAINMENT".tr(),
            background: "assets/backgrounds/phrase_background/fun/leisure and entertainment.png",
            category: 'entertainment',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FUN_SOCIAL".tr(),
            background: "assets/backgrounds/phrase_background/fun/social_event.png",
            category: 'social',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FUN_SPORT".tr(),
            background: "assets/backgrounds/phrase_background/fun/sports.png",
            category: 'sport',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_FUN_FACILITIES".tr(),
            background: "assets/backgrounds/phrase_background/fun/entertainment facilities.png",
            category: 'facilities',
            isMenu: false,
            ),
          ];
        case 'other':
          return [
            (
            title: "RES_PHRASE_OTHER".tr(),
            background: "assets/backgrounds/phrase_background/other/other.png",
            category: 'other',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_ITEM".tr(),
            background: "assets/backgrounds/phrase_background/other/things.png",
            category: 'item',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_INSTITUTION".tr(),
            background: "assets/backgrounds/phrase_background/other/institutions.png",
            category: 'institution',
            isMenu: false,
            ),
            (
            title: "RES_PHRASE_CLIMATE".tr(),
            background: "assets/backgrounds/phrase_background/other/environment and climate.png",
            category: 'climate',
            isMenu: false,
            ),
          ];
      }
      return []; // invalid category

    case 'sentences':
      if (path.length <= 1) {
        return [
          (
          title: "RES_SENTENCE_CARE".tr(),
          background: "assets/backgrounds/phrase_sentence_type/care.png",
          category: 'care',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_FOOD".tr(),
          background: "assets/backgrounds/phrase_sentence_type/food.png",
          category: 'food',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_CLOTH".tr(),
          background: "assets/backgrounds/phrase_sentence_type/cloth.png",
          category: 'cloth',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_LIVE".tr(),
          background: "assets/backgrounds/phrase_sentence_type/live.png",
          category: 'live',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_TRANSPORTATION".tr(),
          background: "assets/backgrounds/phrase_sentence_type/transportation.png",
          category: 'transportation',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_EDU".tr(),
          background: "assets/backgrounds/phrase_sentence_type/education.png",
          category: 'education',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_FUN".tr(),
          background: "assets/backgrounds/phrase_sentence_type/fun.png",
          category: 'fun',
          isMenu: true,
          ),
          (
          title: "RES_SENTENCE_OTHER".tr(),
          background: "assets/backgrounds/phrase_sentence_type/other.png",
          category: 'other',
          isMenu: true,
          ),
        ];
      }
      //phrase level 1
      switch (path[1]) {
        case 'care':
          return [
            (
            title: "RES_SENTENCE_CARE_CONDITION".tr(),
            background: "assets/backgrounds/sentence_background/care/discomfort.png",
            category: 'condition',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_CARE_BEHAVIOR".tr(),
            background: "assets/backgrounds/sentence_background/care/medical_activities.png",
            category: 'behavior_inquiry',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_CARE_GUIDE".tr(),
            background: "assets/backgrounds/sentence_background/care/caring_instruction.png",
            category: 'guide',
            isMenu: false,
            ),
          ];
        case 'food':
          return [
            (
            title: "RES_SENTENCE_FOOD_RESTAURANT".tr(),
            background: "assets/backgrounds/sentence_background/food/restaurant.png",
            category: 'restaurant',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_FOOD_MARKET".tr(),
            background: "assets/backgrounds/sentence_background/food/market.png",
            category: 'market',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_FOOD_DAILY".tr(),
            background: "assets/backgrounds/sentence_background/food/daily_food.png",
            category: 'daily',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_FOOD_CULINARY".tr(),
            background: "assets/backgrounds/sentence_background/food/cooking.png",
            category: 'cooking',
            isMenu: false,
            ),
          ];
        case 'cloth':
          return [
            (
            title: "RES_SENTENCE_WEARING".tr(),
            background: "assets/backgrounds/sentence_background/cloth/wearing.png",
            category: 'wearing',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_CLOTH_WASHING".tr(),
            background: "assets/backgrounds/sentence_background/cloth/washing.png",
            category: 'washing',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_CLOTH_SHOPPING".tr(),
            background: "assets/backgrounds/sentence_background/cloth/shopping.png",
            category: 'shopping',
            isMenu: false,
            ),
          ];
        case 'live':
          return [
            (
            title: "RES_SENTENCE_LIVE_EVERYDAY".tr(),
            background: "assets/backgrounds/sentence_background/live/daily_life.png",
            category: 'everyday',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_LIVE_ENVIRONMENT".tr(),
            background: "assets/backgrounds/sentence_background/live/living_environment.png",
            category: 'environment',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_LIVE_FAMILY".tr(),
            background: "assets/backgrounds/sentence_background/live/family_interaction.png",
            category: 'family',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_LIVE_NEIGHBORHOOD".tr(),
            background: "assets/backgrounds/sentence_background/live/neighbour.png",
            category: 'neighborhood',
            isMenu: false,
            ),
          ];
        case 'transportation':
          return [
            (
            title: "RES_SENTENCE_TRANSPORTATION_ACTIVITY".tr(),
            background: "assets/backgrounds/sentence_background/transportation/outdoor_activity.png",
            category: 'activity',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_TRANSPORTATION_VEHICLE".tr(),
            background: "assets/backgrounds/sentence_background/transportation/transport_tool.png",
            category: 'vehicle',
            isMenu: false,
            ),
          ];
        case 'education':
          return [
            (
            title: "RES_SENTENCE_MENTALHEALTH".tr(),
            background: "assets/backgrounds/sentence_background/education/emotional_support.png",
            category: 'mental_health',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_EDU_HOBBIES".tr(),
            background: "assets/backgrounds/sentence_background/education/hobby.png",
            category: 'hobbies',
            isMenu: false,
            ),
          ];
        case 'fun':
          return [
            (
            title: "RES_SENTENCE_FUN_LEISURE".tr(),
            background: "assets/backgrounds/sentence_background/fun/entertainment activities.png",
            category: 'leisure',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_FUN_SOCIAL".tr(),
            background: "assets/backgrounds/sentence_background/fun/social_activity.png",
            category: 'social',
            isMenu: false,
            ),
            (
            title: "RES_SENTENCE_FUN_SPORTS".tr(),
            background: "assets/backgrounds/sentence_background/fun/sports.png",
            category: 'sports',
            isMenu: false,
            ),
          ];
        case 'other':
          return [
            (
            title: "RES_SENTENCE_OTHER".tr(),
            background: "assets/backgrounds/sentence_background/other/others.png",
            category: 'sentence_other',
            isMenu: false,
            ),
          ];
      }
      return []; // invalid category
  }

  return []; // invalid type
}