import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote_model.dart';

class QuoteService {
  static const String _url = 'https://zenquotes.io/api/random';

  Future<QuoteModel> fetchRandomQuote() async {
    try {
      final response = await http.get(Uri.parse(_url));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          return QuoteModel.fromJson(data[0]);
        }
        throw Exception('Empty response');
      } else {
        throw Exception('Failed to load quote');
      }
    } catch (e) {
      
      return QuoteModel(
        content: "The only way to do great work is to love what you do.",
        author: "Steve Jobs",
      );
    }
  }
}
