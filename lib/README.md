# code 撰寫規定
* 可以包進 dir 的盡量包起來，這樣可以分流

1. 所有 function 以及 變數 必須以 lowerCamelCase 的方法命名
2. 所有檔案的命名規則為 `<whichpage>_<whichpart>_<whichfunction>.dart`
    * 以底線隔開並且盡量把名稱寫清楚
    * 資料夾為 lowercamelCase 命名
    * 資料夾為一個命名空間，盡量不要在更內部的 packet 調用到外部的 packet
   
到此一遊
https://www.figma.com/file/LZTCFpHdyGhcAD6jV6qJtX/Kasih-App?type=design&node-id=331-2538&mode=design&t=7rLSjyQ0xs8F3F3n-0

# 最外面的那一包 firebase_option 是為了登入使用的