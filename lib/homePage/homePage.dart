import 'dart:ffi';

import 'package:flutter/material.dart';

import 'package:carousel_slider/carousel_slider.dart'; // 左右滑圖片

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double carouselHeight = 268.0;
  double carouselWidth = 372.0;
  double carouselMargin = 30.0;
  int carouselItemCnt = 5; // 到時候有多少東西用這個建立，也可以建立資料庫讓他讀資料庫和連結
  int currentIndex = 0;

  // bottom
  double bottomItemMargin = 15;
  double bottomBorderRadious = 10.0;
  @override
  Widget build(BuildContext context) {
    List<Widget> carouselItems = _buildCarousel();
    List<Widget> carouselPages = _buildCarouselPage();
    return Container(
      margin: EdgeInsets.only(left: carouselMargin, right: carouselMargin),
      child: Column(
        children: [
          CarouselSlider(
            //NOTE: 上方的 slider
            options: CarouselOptions(
              height: carouselHeight,
              viewportFraction: 1,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              enlargeCenterPage: true,
              onPageChanged: (index, reason) {
                setState(() {
                  print(index);
                  currentIndex = index;
                });
              },
            ),
            items: carouselItems.map((Widget container) {
              return Builder(
                builder: (BuildContext context) {
                  return container;
                },
              );
            }).toList(),
          ),
          Row(
            // NOTE: slider 的 page 編號
            mainAxisAlignment: MainAxisAlignment.center,
            children: carouselPages,
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: const Align(
              alignment: Alignment.centerLeft,
              // 字體都在這邊設置，之後會全部統一
              child: Text(
                "Features",
                style: TextStyle(
                    fontFamily: "roboto", fontSize: 24), // TODO 改成 global 大小
              ),
            ),
          ),
          // 下方 Feature
          Expanded(
              child: Column(
            children: [
              InkWell(
                onTap: () {
                  print("Card tapped!"); // TODO 這邊放給他們連結
                },
                child: Card(
                  margin: EdgeInsets.only(bottom: bottomItemMargin),
                  color: Colors.blueGrey,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(bottomBorderRadious)),
                      side: const BorderSide(width: 5, color: Colors.transparent)),
                  child: const SizedBox(
                      width: 372,
                      height: 135,
                      child: Center(child: Text("temp"))),
                ),
              ),
              Row(
                children: [
                  // 左邊
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        print("Card tapped!"); // TODO 這邊放給他們連結
                      },
                      child: Card(
                        margin: EdgeInsets.only(
                            bottom: bottomItemMargin, right: bottomItemMargin),
                        color: Colors.blueGrey,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(bottomBorderRadious)),
                            side: const BorderSide(
                                width: 5, color: Colors.transparent)),
                        child: const SizedBox(
                            width: 372 / 2 - 30,
                            height: 135,
                            child: Center(child: Text("temp"))),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        print("Card tapped!"); // TODO 這邊放給他們連結
                      },
                      child: Card(
                        margin: EdgeInsets.only(
                            bottom: bottomItemMargin, left: bottomItemMargin),
                        color: Colors.blueGrey,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(bottomBorderRadious)),
                            side: const BorderSide(
                                width: 5, color: Colors.transparent)),
                        child: const SizedBox(
                            width: 372 / 2 - 30,
                            height: 135,
                            child: Center(child: Text("temp"))),
                      ),
                    ),
                  )
                ],
              )
            ],
          ))
        ],
      ),
    );
  }

  // 下排的 物件以及快捷鍵都在這邊做設定
  Widget buildListViewItem(BuildContext context, int index) {
    return InkWell(
      onTap: () {
        print("Card tapped!"); // TODO 這邊放給他們連結
      },
      child: Card(
        margin: EdgeInsets.only(bottom: carouselMargin),
        color: Colors.blueGrey,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(25.0)),
            side: BorderSide(width: 5, color: Colors.transparent)),
        child: const SizedBox(
            width: 372, height: 135, child: Center(child: Text("temp"))),
      ),
    );
  }

  List<Widget> _buildCarousel() {
    // TODO 在這邊新增你想要的東西
    return [
      for (int i = 0; i < carouselItemCnt; i++)
        InkWell(
          onTap: () {
            // TODO 可能可以新增連結
            print("Card tapped!"); // TODO 這邊放給他們連結
          },
          child: Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(bottomItemMargin)),
                side: const BorderSide(width: 5, color: Colors.green)),
            color: Colors.green,
            margin:
                EdgeInsets.only(top: carouselMargin, bottom: carouselMargin),
            child: SizedBox(
              width: carouselWidth,
              height: carouselHeight,
              child: Center(
                // child: Image.asset(name)
                // TODO: 這邊換成要給他們看的圖片
                child: Text('Page $i'),
              ),
            ),
          ),
        ),
      // 添加更多的 Carousel Item
    ];
  }

  List<Widget> _buildCarouselPage() {
    return [
      for (int i = 0; i < carouselItemCnt; i++)
        Container(
          height: 10,
          width: 10,
          margin: const EdgeInsets.only(left: 10, right: 10),
          decoration: BoxDecoration(
            color: currentIndex == i ? Colors.red : Colors.grey,
            shape: BoxShape.circle,
          ),
        )
    ];
  }
}

// 這個 widget 讓別人知道還在製作
class UnderConstructionWidget extends StatelessWidget {
  const UnderConstructionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Under Construction",
        style: TextStyle(
          fontSize: 24.0, // TODO 改成 global 大小
          fontWeight: FontWeight.bold, // 自定义字体粗细
          color: Colors.red, // 自定义文本颜色
        ),
      ),
    );
  }
}
