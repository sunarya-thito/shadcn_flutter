import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../test_helper.dart';

void main() {
  group('CalendarGrid', () {
    testWidgets('renders calendar grid with data', (tester) async {
      final gridData = CalendarGridData(month: 3, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: gridData,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      expect(find.byType(CalendarGrid), findsOneWidget);
      // CalendarGrid contains a Column
      expect(
        find.descendant(
          of: find.byType(CalendarGrid),
          matching: find.byType(Column),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders weekday headers', (tester) async {
      final gridData = CalendarGridData(month: 3, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: gridData,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      // Should have weekday abbreviations (Mo, Tu, We, Th, Fr, Sa, Su)
      expect(find.text('Mo'), findsOneWidget);
      expect(find.text('Tu'), findsOneWidget);
      expect(find.text('We'), findsOneWidget);
      expect(find.text('Th'), findsOneWidget);
      expect(find.text('Fr'), findsOneWidget);
      expect(find.text('Sa'), findsOneWidget);
      expect(find.text('Su'), findsOneWidget);
    });

    testWidgets('renders all grid items', (tester) async {
      final gridData = CalendarGridData(month: 3, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: gridData,
            itemBuilder: (item) => Container(
              key: ValueKey(item.date),
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      // Should have all the date items from the grid (42 items) + 7 weekday headers = 49 total
      final containersInGrid = find.descendant(
        of: find.byType(CalendarGrid),
        matching: find.byType(Container),
      );
      expect(containersInGrid, findsNWidgets(49)); // 7 weekdays + 42 dates
    });

    testWidgets('itemBuilder is called for each grid item', (tester) async {
      final gridData = CalendarGridData(month: 3, year: 2024);
      final renderedItems = <CalendarGridItem>[];

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: gridData,
            itemBuilder: (item) {
              renderedItems.add(item);
              return Container(
                alignment: Alignment.center,
                child: Text(item.date.day.toString()),
              );
            },
          ),
        ),
      );

      expect(renderedItems.length, equals(gridData.items.length));
      expect(renderedItems, equals(gridData.items));
    });

    testWidgets('handles different months', (tester) async {
      // Test February (shorter month)
      final febData = CalendarGridData(month: 2, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: febData,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      expect(find.byType(CalendarGrid), findsOneWidget);
    });

    testWidgets('handles leap year February', (tester) async {
      // Test February in leap year
      final leapFebData = CalendarGridData(
        month: 2,
        year: 2024,
      ); // 2024 is leap year

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: leapFebData,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      expect(find.byType(CalendarGrid), findsOneWidget);
    });

    testWidgets('handles December', (tester) async {
      final decData = CalendarGridData(month: 12, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: decData,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      expect(find.byType(CalendarGrid), findsOneWidget);
    });

    testWidgets('CalendarGridData creates correct data for March 2024', (
      tester,
    ) async {
      final data = CalendarGridData(month: 3, year: 2024);

      expect(data.month, equals(3));
      expect(data.year, equals(2024));
      expect(
        data.items.length,
        greaterThan(28),
      ); // Should include adjacent month days
      expect(data.items.length % 7, equals(0)); // Should be complete weeks
    });

    testWidgets('CalendarGridData creates correct data for February 2024', (
      tester,
    ) async {
      final data = CalendarGridData(month: 2, year: 2024);

      expect(data.month, equals(2));
      expect(data.year, equals(2024));
      expect(
        data.items.length,
        greaterThan(28),
      ); // Should include adjacent month days
      expect(data.items.length % 7, equals(0)); // Should be complete weeks
    });

    testWidgets('CalendarGridItem has correct properties', (tester) async {
      final date = DateTime(2024, 3, 15);
      final item = CalendarGridItem(date, 5, false, 2);

      expect(item.date, equals(date));
      expect(item.indexInRow, equals(5));
      expect(item.rowIndex, equals(2));
      expect(item.fromAnotherMonth, isFalse);
    });

    testWidgets('CalendarGridItem isToday works correctly', (tester) async {
      final today = DateTime.now();
      final todayItem = CalendarGridItem(today, 0, false, 0);
      final otherDate = DateTime(2024, 1, 1);
      final otherItem = CalendarGridItem(otherDate, 0, false, 0);

      expect(todayItem.isToday, isTrue);
      expect(otherItem.isToday, isFalse);
    });

    testWidgets('CalendarGridItem equality works', (tester) async {
      final date = DateTime(2024, 3, 15);
      final item1 = CalendarGridItem(date, 5, false, 2);
      final item2 = CalendarGridItem(date, 5, false, 2);
      final item3 = CalendarGridItem(date, 6, false, 2);

      expect(item1, equals(item2));
      expect(item1, isNot(equals(item3)));
      expect(item1.hashCode, equals(item2.hashCode));
    });

    testWidgets('CalendarGridData equality works', (tester) async {
      final data1 = CalendarGridData(month: 3, year: 2024);
      final data2 = CalendarGridData(month: 3, year: 2024);
      final data3 = CalendarGridData(month: 4, year: 2024);

      // Same month/year should be equal
      expect(data1, equals(data2));
      // Different month should not be equal
      expect(data1, isNot(equals(data3)));
    });

    testWidgets('grid includes dates from previous month', (tester) async {
      final data = CalendarGridData(month: 3, year: 2024);
      final firstDayOfMonth = DateTime(2024, 3, 1);
      final firstItem = data.items.first;

      // First item should be from February if March 1st is not a Sunday
      if (firstDayOfMonth.weekday != DateTime.sunday) {
        expect(firstItem.fromAnotherMonth, isTrue);
        expect(firstItem.date.month, equals(2)); // February
      }
    });

    testWidgets('grid includes dates from next month', (tester) async {
      final data = CalendarGridData(month: 3, year: 2024);
      final lastItem = data.items.last;

      // Last item should be from April if March doesn't end on Saturday
      final lastDayOfMonth = DateTime(2024, 3, 31);
      if (lastDayOfMonth.weekday != DateTime.saturday) {
        expect(lastItem.fromAnotherMonth, isTrue);
        expect(lastItem.date.month, equals(4)); // April
      }
    });

    testWidgets('current month dates are not fromAnotherMonth', (tester) async {
      final data = CalendarGridData(month: 3, year: 2024);

      final currentMonthItems = data.items.where(
        (item) => item.date.month == 3,
      );
      for (final item in currentMonthItems) {
        expect(item.fromAnotherMonth, isFalse);
      }
    });

    testWidgets('grid has correct number of rows', (tester) async {
      final data = CalendarGridData(month: 3, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: data,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      // Should have weekday header row + date rows
      final expectedRows = (data.items.length / 7).ceil() + 1; // +1 for header
      expect(find.byType(Row), findsNWidgets(expectedRows));
    });

    testWidgets('each row has 7 columns', (tester) async {
      final data = CalendarGridData(month: 3, year: 2024);

      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: data,
            itemBuilder: (item) => Container(
              alignment: Alignment.center,
              child: Text(item.date.day.toString()),
            ),
          ),
        ),
      );

      // Check that each Row has 7 children (except possibly the header)
      final rows = find.byType(Row);
      for (int i = 0; i < rows.evaluate().length; i++) {
        final row = rows.at(i);
        final rowWidget = tester.widget<Row>(row);
        expect(rowWidget.children.length, equals(7));
      }
    });

    testWidgets('CalendarGridData starts weeks on Sunday by default', (
      tester,
    ) async {
      final data = CalendarGridData(month: 3, year: 2024);

      expect(data.firstDayOfWeek, equals(DateTime.sunday));
      expect(data.items.first.date, equals(DateTime(2024, 2, 25)));
    });

    testWidgets('CalendarGridData starts weeks on firstDayOfWeek', (
      tester,
    ) async {
      final data = CalendarGridData(
        month: 3,
        year: 2024,
        firstDayOfWeek: DateTime.monday,
      );

      // March 1st 2024 is a Friday, so Monday to Thursday come from February.
      expect(data.items.first.date, equals(DateTime(2024, 2, 26)));
      final firstOfMonth = data.items.firstWhere(
        (item) => !item.fromAnotherMonth,
      );
      expect(firstOfMonth.date, equals(DateTime(2024, 3, 1)));
      expect(firstOfMonth.indexInRow, equals(4));
    });

    testWidgets('CalendarGridData has no leading days when the month starts on '
        'firstDayOfWeek', (tester) async {
      // April 1st 2024 is a Monday.
      final data = CalendarGridData(
        month: 4,
        year: 2024,
        firstDayOfWeek: DateTime.monday,
      );

      expect(data.items.first.date, equals(DateTime(2024, 4, 1)));
      expect(data.items.first.fromAnotherMonth, isFalse);
    });

    testWidgets('each day of the month sits in the column of its weekday', (
      tester,
    ) async {
      for (
        var firstDayOfWeek = DateTime.monday;
        firstDayOfWeek <= DateTime.sunday;
        firstDayOfWeek++
      ) {
        for (var month = 1; month <= 12; month++) {
          final data = CalendarGridData(
            month: month,
            year: 2024,
            firstDayOfWeek: firstDayOfWeek,
          );

          expect(data.items.length % 7, equals(0));
          for (final item in data.items.where((i) => !i.fromAnotherMonth)) {
            expect(
              (item.date.weekday - firstDayOfWeek) % 7,
              equals(item.indexInRow),
              reason: '${item.date} with weeks from $firstDayOfWeek',
            );
          }
        }
      }
    });

    testWidgets('days of adjacent months are whole days in their columns', (
      tester,
    ) async {
      // Only fails in a time zone with daylight saving time, such as
      // Europe/Amsterdam: 2024 crosses it at the end of March and October.
      for (
        var firstDayOfWeek = DateTime.monday;
        firstDayOfWeek <= DateTime.sunday;
        firstDayOfWeek++
      ) {
        for (var month = 1; month <= 12; month++) {
          final data = CalendarGridData(
            month: month,
            year: 2024,
            firstDayOfWeek: firstDayOfWeek,
          );

          for (final item in data.items.where((i) => i.fromAnotherMonth)) {
            final date = item.date;
            final reason = '$date in month $month, weeks from $firstDayOfWeek';
            expect(
              date,
              equals(DateTime(date.year, date.month, date.day)),
              reason: reason,
            );
            expect(
              (date.weekday - firstDayOfWeek) % 7,
              equals(item.indexInRow),
              reason: reason,
            );
          }
        }
      }
    });

    testWidgets('CalendarGridData equality includes firstDayOfWeek', (
      tester,
    ) async {
      final sunday = CalendarGridData(month: 4, year: 2024);
      final monday = CalendarGridData(
        month: 4,
        year: 2024,
        firstDayOfWeek: DateTime.monday,
      );

      expect(sunday, isNot(equals(monday)));
    });

    testWidgets('weekday header starts on Sunday by default', (tester) async {
      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: CalendarGridData(month: 3, year: 2024),
            itemBuilder: (item) => Text(item.date.day.toString()),
          ),
        ),
      );

      expect(
        tester.getCenter(find.text('Su')).dx,
        lessThan(tester.getCenter(find.text('Mo')).dx),
      );
    });

    testWidgets('weekday header starts on firstDayOfWeek', (tester) async {
      await tester.pumpWidget(
        SimpleApp(
          child: CalendarGrid(
            data: CalendarGridData(
              month: 3,
              year: 2024,
              firstDayOfWeek: DateTime.monday,
            ),
            itemBuilder: (item) => Text(item.date.day.toString()),
          ),
        ),
      );

      expect(
        tester.getCenter(find.text('Mo')).dx,
        lessThan(tester.getCenter(find.text('Tu')).dx),
      );
      expect(
        tester.getCenter(find.text('Sa')).dx,
        lessThan(tester.getCenter(find.text('Su')).dx),
      );
    });
  });
}
