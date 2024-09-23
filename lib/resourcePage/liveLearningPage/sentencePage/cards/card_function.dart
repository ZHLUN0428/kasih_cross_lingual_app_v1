import 'cards_category/transportation/activity.dart';
import 'cards_category/transportation/vehicle.dart';
import 'cards_category/care/condition.dart';
import 'cards_category/care/behavior_inquiry.dart';
import 'cards_category/care/guide.dart';
import 'cards_category/food/cooking.dart';
import 'cards_category/food/daily.dart';
import 'cards_category/food/market.dart';
import 'cards_category/food/restaurant.dart';
import 'cards_category/cloth/washing.dart';
import 'cards_category/cloth/wearing.dart';
import 'cards_category/cloth/shopping.dart';
import 'cards_category/live/neighborhood.dart';
import 'cards_category/live/environment.dart';
import 'cards_category/live/everyday.dart';
import 'cards_category/live/family.dart';
import 'cards_category/education/mental_health.dart';
import 'cards_category/education/hobby.dart';
import 'cards_category/fun/leisure.dart';
import 'cards_category/fun/sports.dart';
import 'cards_category/fun/social.dart';
import 'cards_category/other/others.dart';

/*
all img & .wav file in assets/resource
category        =>folder subpath

condition       =>care/discomfort_condition
behavior_inquiry=>care/medical_behaviour
guide           =>care/caring_instruction
daily           =>food/daily_food_and_drink
restaurant      =>food/restaurant
market          =>food/market
cooking         =>food/cooking
wearing         =>cloth/wearing_and_changing
washing         =>cloth/washing_and_maintenance_related
shopping        =>cloth/cloth_shopping
everyday        =>live/daily_life
environment     =>live/living_environment
family          =>live/family_interaction
neighborhood    =>live/neighborhood
activity        =>transportation/outdoor_activities
vehicle         =>transportation/transportation
mental_health   =>education/emotional_support
hobbies         =>education/hobby
leisure         =>fun/leisure_and_entertainment
social          =>fun/social activities
sports          =>fun/sports
sentence_other  =>other/others
*/

//Care
List<Map<String, String>> condition = createCondition();
List<Map<String, String>> behavior = createBehavior();
List<Map<String, String>> guide = createGuide();
//Food
List<Map<String, String>> daily = createDaily();
List<Map<String, String>> cooking = createCooking();
List<Map<String, String>> market = createMarket();
List<Map<String, String>> restaurant = createRestaurant();
//Cloth
List<Map<String, String>> washing = createWashing();
List<Map<String, String>> wearing = createWearing();
List<Map<String, String>> shopping = createShopping();
//Live
List<Map<String, String>> neighborhood = createNeighborhood();
List<Map<String, String>> family = createFamily();
List<Map<String, String>> everyday = createEveryday();
List<Map<String, String>> environment = createEnvironment();
//Transportation
List<Map<String, String>> activity = createActivity();
List<Map<String, String>> vehicle = createVehicle();
//Education
List<Map<String, String>> mentalHealth = createMental();
List<Map<String, String>> hobby = createHobby();
//Fun
List<Map<String, String>> leisure = createLeisure();
List<Map<String, String>> social = createSocial();
List<Map<String, String>> sports = createSports();
//Other
List<Map<String, String>> others = createOthers();
List<Map<String, String>> allSentencesCard = [
  ...guide,
  ...behavior,
  ...condition,
  ...daily,
  ...cooking,
  ...market,
  ...restaurant,
  ...family,
  ...everyday,
  ...environment,
  ...neighborhood,
  ...wearing,
  ...washing,
  ...shopping,
  ...activity,
  ...vehicle,
  ...mentalHealth,
  ...hobby,
  ...leisure,
  ...sports,
  ...social,
  ...others
];
List<Map<String, String>> buildSentencesCard() {
  return allSentencesCard;
}

Future<List<Map<String, String>>> findSentencesCard(String query) async {
  return allSentencesCard.where((map) {
    String lowerQuery = query.toLowerCase();

    return (map["zh"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["id"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["en"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["tai"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["tailo"]?.toLowerCase().contains(lowerQuery) ?? false);
  }).toList();
}
