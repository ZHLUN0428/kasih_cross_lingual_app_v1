# Kasih Cross-Lingual App

A cross-lingual Flutter application that integrates **translation**, **resources**, **live learning**, and **custom user features**.  
This project uses **Easy Localization**, **Firebase**, and other Flutter plugins to provide a multilingual and interactive experience.

---

## 📂 Project Structure

```
kasih_cross_lingual_app/
│
├── lib/
│   ├── app/                # App root setup
│   ├── controls/           # Controllers (auth, audio, translation history…)
│   ├── features/           # Feature modules
│   │   ├── home/           # HomePage with carousel
│   │   ├── translate/      # Translation page
│   │   ├── resources/      # Resource center
│   │   └── settings/       # Settings page
│   ├── resourcePage/       # Sub-pages (search, live learning…)
│   ├── functions/          # Shared utility functions
│   └── main.dart           # App entry point
│
├── pubspec.yaml
└── README.md
```

---

## 🌐 Localization Setup

- Uses **easy_localization**.
- Translation JSON files are stored under `assets/translations/`.
- Supported locales:
  - **zh-TW** (Traditional Chinese)
  - **en** (English)
  - **id** (Indonesian)

Example `zh-TW.json`:

```json
{
  "HOME_APPBAR_TITLE_TXT": "Kasih 應用程式",
  "HOME_CAROUS_1955_TXT": "1955 輔導專線",
  "HOME_EMERG_TELEPHONE_TXT": "緊急電話",
  "HOME_DISH_TXT": "健康餐飲",
  "HOME_NEWS_TXT": "最新消息",
  "HOME_FEAT_TXT": "功能區",
  "HOME_DAILY_CARE_TXT": "日常照護",
  "RES_MUSIC_PLAYER": "音樂播放器",
  "HOME_WOUND_CARE_TXT": "傷口護理",
  "HOME_DEMENTIA_CARE_TXT": "失智照護",
  "MAIN_BOTTOMBAR_HOME_BTN": "首頁",
  "MAIN_BOTTOMBAR_TRANSLATE_BTN": "翻譯",
  "MAIN_BOTTOMBAR_RESOURCE_BTN": "資源",
  "MAIN_BOTTOMBAR_ACCOUNT_BTN": "設定"
}
```
