//category name rule below
// 醫療器材 medical_equipment                       =>care/medical_equipment
// 護理行為 behavior                                =>care/nursing_activity
// 堅果種子類 nut                                   =>food/nuts
// 油脂類 oil                                       =>food/oils
// 調味料 seasoning                                 =>food/seasonings
// 水果類 fruit                                     =>food/fruit
// 乳品類 dairy                                     =>food/milk
// 豆魚蛋肉類 meat                                  =>food/Beans, fish, eggs and meat
// 蔬菜類 vegetable                                 =>food/vegetables
// 全穀雜糧類 grain                                  =>food/grains
// 飲品類 drink                                     =>food/beverages
// 衣物 cloth                                       =>cloth/clothing
// 配件 accessory                                   =>cloth/accessories
// 家具 furniture                                   =>live/furniture
// 空間 space                                       =>live/room
// 居家用品 houseware                               =>live/houseware
// 居家用品 houseware                               =>live/houseware
// 交通工具 traffic_tool                            =>transportation/transportation
// 出行用品 supply                                  =>transportation/travel_supplies
// 學習工具 education_tool                          =>education/learning_tools
// 教育設施 education_measure                       =>education/educational_facilities
// 運動 sport                                       =>fun/sports
// 娛樂設施 entertain                               =>funleisure_and_entertainment
// social                                          =>fun/social_activities
// facilities                                      =>fun/entertainment facilities
// other                                          =>other/others
// item                                            =>other/things
// institution                                     =>other/institutions
// climate                                         =>other/environment and climate


import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/care/medical_equipment.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/cloth/accessory.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/cloth/cloth.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/education/education_measure.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/education/education_tool.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/dairy.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/drink.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/fruit.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/grain.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/meat.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/nut.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/oil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/seasoning.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/food/vegetable.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/fun/entertainment.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/fun/facilities.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/fun/sport.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/live/furniture.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/live/houseware.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/live/space.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/other/climate.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/other/institution.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/other/other.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/other/things.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/transportation/supply.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/cards_category/transportation/traffic_tool.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/sentencePage/cards/cards_category/care/behavior_inquiry.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/sentencePage/cards/cards_category/fun/social.dart';

List<Map<String,String>> medicalEquipment=createMedicalEquipment();
List<Map<String,String>> behavior=createBehavior();
List<Map<String,String>> accessory=createAccessory();
List<Map<String,String>> cloth=createCloth();
List<Map<String,String>> educationMeasure=createEducationMeasure();
List<Map<String,String>> educationTool=createEducationTool();
List<Map<String,String>> dairy=createDairy();
List<Map<String,String>> drink=createDrink();
List<Map<String,String>> fruit=createFruit();
List<Map<String,String>> grain=createGrain();
List<Map<String,String>> meat=createMeat();
List<Map<String,String>> nut=createNut();
List<Map<String,String>> oil=createOil();
List<Map<String,String>> seasoning=createSeasoning();
List<Map<String,String>> vegetable=createVegetable();
List<Map<String,String>> entertainment=createEntertainment();
List<Map<String,String>> facilities=createFacilities();
List<Map<String,String>> social=createSocial();
List<Map<String,String>> sport=createSport();
List<Map<String,String>> furniture=createFurniture();
List<Map<String,String>> houseware=createHouseware();
List<Map<String,String>> space=createSpace();
List<Map<String,String>> climate=createClimate();
List<Map<String,String>> institution=createInstitution();
List<Map<String,String>> other=createOther();
List<Map<String,String>> things=createThings();
List<Map<String,String>> supply=createSupply();
List<Map<String,String>> trafficTool=createTrafficTool();

List<Map<String, String>> buildCard() {
  return [
   ...medicalEquipment,
  ...behavior,
  ...accessory,
  ...cloth,
  ...educationMeasure,
  ...educationTool,
  ...dairy,
  ...drink,
  ...fruit,
  ...grain,
  ...meat,
  ...nut,
  ...oil,
  ...seasoning,
  ...vegetable,
  ...entertainment,
  ...facilities,
  ...social,
  ...sport,
  ...furniture,
  ...houseware,
  ...space,
  ...climate,
  ...institution,
  ...other,
  ...things,
  ...supply,
  ...trafficTool,
  ];
}
