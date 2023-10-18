# code 撰寫規定
* 可以包進 dir 的盡量包起來，這樣可以分流

1. 所有 function 以及 變數 必須以 lowerCamelCase 的方法命名
2. 所有檔案的命名規則為 `<whichpage>_<whichpart>_<whichfunction>.dart`
    * 以底線隔開並且盡量把名稱寫清楚
    * 資料夾為 lowercamelCase 命名
    * 資料夾為一個命名空間，盡量不要在更內部的 packet 調用到外部的 packet

https://www.figma.com/file/LZTCFpHdyGhcAD6jV6qJtX/Kasih-App?type=design&node-id=331-2538&mode=design&t=7rLSjyQ0xs8F3F3n-0

# 最外面的那一包 firebase_option 是為了登入使用的


# flutter develop version
```bash
$ flutter --version
Flutter 3.11.0-15.0.pre.38 • channel main • https://github.com/flutter/flutter.git
Framework • revision cab21c213c (5 months ago) • 2023-05-28 18:58:12 -0400
Engine • revision a03d5c9977
Tools • Dart 3.1.0 (build 3.1.0-155.0.dev) • DevTools 2.23.1
```

# 2023/10/18 -- 更新至 flutter 最新版本

```bash
Flutter 3.16.0-12.0.pre.118 • channel main • https://github.com/flutter/flutter.git
Framework • revision 8a4c81b54a (2 hours ago) • 2023-10-18 01:56:30 -0400
Engine • revision 1de09d13e7
Tools • Dart 3.3.0 (build 3.3.0-35.0.dev) • DevTools 2.28.1
```