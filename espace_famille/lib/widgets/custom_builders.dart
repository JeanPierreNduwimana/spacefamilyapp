import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class CustomFutureBuilder<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(T) widgetToShow;
  final Color? color;
  final Widget? hasErrorWidget;
  const CustomFutureBuilder({super.key, required this.future, required this.widgetToShow, this.hasErrorWidget, this.color});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return hasErrorWidget ?? Center(child: Text('Erreur: ${snapshot.error}'));
        }

        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        if (isLoading) {
          return Center(child: WidgetService().loadingCircle(color: color));
        }

        if (!snapshot.hasData) {
          return Center(child: Text('No data available'));
        }

        return widgetToShow(snapshot.data as T);
      },
    );
  }
}

class CustomStreamBuilder<T> extends StatelessWidget {
  final Stream<T> stream;
  final Widget Function(T) widgetToShow;
  final Color? color;
  const CustomStreamBuilder({super.key, required this.widgetToShow, required this.stream, this.color});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        if (isLoading) {
          return Center(child: WidgetService().loadingCircle(color: color));
        }
        if (!snapshot.hasData) {
          return Center(child: Text('No data available'));
        }
        return widgetToShow(snapshot.data as T);
      },
    );
  }
}
