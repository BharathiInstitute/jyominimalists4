import 'package:flutter/material.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  int hoveredIndex = -1;
  bool showDropdown = false;
  int openDropdownIndex = -1; // -1 means no dropdown, 0 for ABOUT, 1 for BLOG, etc.

  final List<String> menuItems = [
    'ABOUT',
    'BLOG',
    'PODCAST',
    'BOOKS',
    'FILMS',
    'EVENTS',
    'RESOURCES',
    'COUNSELING'
  ];

  final List<String> aboutDropdownItems = [
    'Our Story',
    'Team',
    'Careers',
    'Press',
    'Mission & Values',
    'Contact Us',
  ];

  final List<String> blogDropdownItems = [
    'Latest Posts',
    'Minimalism Tips',
    'Guest Articles',
    'Archives',
    'Categories',
  ];

  // To get the position of the ABOUT and BLOG menu items
  final GlobalKey aboutKey = GlobalKey();
  final GlobalKey blogKey = GlobalKey();
  final GlobalKey stackKey = GlobalKey();
  double dropdownLeft = 0;
  double dropdownTop = 0;

  void _showDropdown(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox = (index == 0 ? aboutKey : blogKey).currentContext?.findRenderObject() as RenderBox?;
      final RenderBox? stackBox = stackKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && stackBox != null) {
        final Offset itemOffset = renderBox.localToGlobal(Offset.zero);
        final Offset stackOffset = stackBox.localToGlobal(Offset.zero);
        setState(() {
          dropdownLeft = itemOffset.dx - stackOffset.dx;
          dropdownTop = itemOffset.dy - stackOffset.dy + renderBox.size.height;
          showDropdown = true;
          openDropdownIndex = index;
        });
      } else {
        setState(() {
          showDropdown = true;
          openDropdownIndex = index;
        });
      }
    });
  }

  void _hideDropdown() {
    setState(() {
      showDropdown = false;
      openDropdownIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double menuWidth = screenWidth * 0.9;
    double dropdownWidth = screenWidth < 400 ? screenWidth * 0.8 : 220;

    // Responsive font size and spacing
    double menuFontSize = screenWidth < 400
        ? 8          // Mobile
        : screenWidth < 900
            ? 12       // Tablet
            : 16;      // Web
    double menuSpacing = screenWidth < 500 ? 8 : 20;
    double menuUnderlineWidth = screenWidth < 500 ? 30 : 60;
    double dropdownFontSize = screenWidth < 400 ? 8 : 14;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        key: stackKey,
        children: [
          Column(
            children: [
              const SizedBox(height: 50),
              const Center(
                child: Text(
                  'the minimalists',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 1,
                width: menuWidth,
                color: const Color.fromARGB(255, 73, 72, 72),
              ),
              const SizedBox(height: 0),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    screenWidth < 400 ? menuItems.length - 1 : menuItems.length, // Exclude COUNSELING on mobile
                    (i) {
                      final isAbout = i == 0;
                      final isBlog = i == 1;
                      return MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            hoveredIndex = i;
                            if (isAbout || isBlog) {
                              openDropdownIndex = i;
                              _showDropdown(i);
                            }
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            hoveredIndex = -1;
                            if (isAbout || isBlog) {
                              Future.delayed(const Duration(milliseconds: 100), () {
                                if (!showDropdown) _hideDropdown();
                                openDropdownIndex = -1;
                              });
                            }
                          });
                        },
                        child: Column(
                          key: isAbout
                              ? aboutKey
                              : isBlog
                                  ? blogKey
                                  : null,
                          children: [
                            Container(
                              height: 2,
                              width: hoveredIndex == i ? menuUnderlineWidth : 0,
                              color: Colors.white,
                            ),
                            SizedBox(height: screenWidth < 500 ? 12 : 24),
                            Text(
                              menuItems[i],
                              style: TextStyle(
                                color: hoveredIndex == i
                                    ? Colors.white
                                    : const Color.fromARGB(255, 70, 68, 68),
                                fontSize: menuFontSize,
                                fontWeight: hoveredIndex == i
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ).expand((widget) sync* {
                    yield widget;
                    yield SizedBox(width: menuSpacing);
                  }).toList(),
                ),
              ),
              // Add COUNSELING below for mobile
              if (screenWidth < 400)
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 2,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 6),
                      ),
                      Text(
                        'COUNSELING',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: menuFontSize + 2,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          // Floating dropdown
          if (showDropdown)
            Positioned(
              top: dropdownTop,
              left: dropdownLeft,
              child: MouseRegion(
                onEnter: (_) {
                  setState(() {
                    showDropdown = true;
                  });
                },
                onExit: (_) {
                  setState(() {
                    showDropdown = false;
                  });
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: dropdownWidth,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: const Color.fromARGB(255, 10, 10, 10), width: 1),
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: (openDropdownIndex == 0 ? aboutDropdownItems : blogDropdownItems)
                          .map((item) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: dropdownFontSize,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
