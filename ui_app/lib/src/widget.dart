import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:fn_nav/fn_nav.dart';
import 'package:material_ui/material_ui.dart'
    as material_ui
    show GlobalMaterialLocalizations;
import 'package:ui_app/src/builder.dart';
import 'package:ui_theme/ui_theme.dart';

class App extends StatelessWidget {
  const new({
    required this.home,
    this.navigatorKey,
    super.key,
    this.title,
    this.builder,
  });

  final String? title;
  final Widget home;
  final GlobalKey<NavigatorState>? navigatorKey;
  final Widget Function(BuildContext, Widget?)? builder;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: title,
      // home: home,

      onGenerateRoute: (settings) {
        return FnNavRoute(settings: settings, builder: (context) => home);
      },

      localizationsDelegates: const [
        material_ui.GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        flutter_localizations.GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh'), // 中文
        Locale('en'), // 英语
      ],
      navigatorKey: navigatorKey,
      navigatorObservers: [FnNav.routeObserver],
      //pageRouteBuilder: FnNavRouteBuilder.new,
      debugShowCheckedModeBanner: false,
      color: UiTheme.primaryColor,
      builder: (context, child) {
        return appBuilder(context, child, builder);
      },
      textStyle: TextStyle(
        color: UiTheme.grey900,
        fontSize: UiTheme.fontSize,
        fontFamily: UiTheme.fontFamily,
        fontWeight: UiTheme.fontWeight,
        fontVariations: UiTheme.fontVariations,
      ),
      locale: const Locale('zh', 'CN'),
    );
  }
}
