import 'package:csv/csv.dart';

void main() {
  final converter = const CsvDecoder();
  print(converter.convert('a,b,c'));
}
