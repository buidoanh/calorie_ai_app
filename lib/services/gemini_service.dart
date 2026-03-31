import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:convert';

class GeminiService {
  final String apiKey;
  late final GenerativeModel _model;

  GeminiService(this.apiKey) {
    // Ép buộc sử dụng phiên bản API 'v1' để ổn định hơn
    _model = GenerativeModel(
      model: 'gemini-1.5-flash', 
      apiKey: apiKey,
    );
  }

  Future<Map<String, dynamic>> analyzeFoodImage(File imageFile) async {
    final imageBytes = await imageFile.readAsBytes();
    
    // Yêu cầu rõ ràng để AI trả về đúng cấu trúc JSON
    final prompt = "Analyze this food image. Provide: name, estimated calories, protein (g), carbs (g), fat (g), and a brief description. "
                   "IMPORTANT: Return ONLY a valid JSON object with keys: 'name', 'calories', 'protein', 'carbs', 'fat', 'details'. "
                   "Do not include any other text or markdown formatting.";

    final content = [
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', imageBytes)
      ])
    ];

    try {
      final response = await _model.generateContent(content);
      final text = response.text;
      if (text == null) throw Exception("Không nhận được phản hồi từ AI");
      
      // Xử lý chuỗi JSON sạch hơn (loại bỏ ```json ... ``` nếu có)
      String cleanText = text.trim();
      if (cleanText.startsWith('```')) {
        cleanText = cleanText.replaceAll(RegExp(r'^```json|```$'), '').trim();
      }
      
      return json.decode(cleanText);
    } catch (e) {
      print("Gemini Error: $e");
      rethrow;
    }
  }

  Future<String> getAIAssistance(String message, List<Map<String, dynamic>> history) async {
    try {
      final chat = _model.startChat();
      final prompt = "Bạn là chuyên gia dinh dưỡng chuyên nghiệp. Đây là lịch sử ăn uống của người dùng: $history. "
                     "Hãy trả lời câu hỏi của người dùng một cách ngắn gọn, hữu ích và thân thiện bằng tiếng Việt: $message";
      
      final response = await chat.sendMessage(Content.text(prompt));
      return response.text ?? "Xin lỗi, tôi không thể xử lý yêu cầu này.";
    } catch (e) {
      print("Chat Error: $e");
      return "Lỗi kết nối AI: $e";
    }
  }
}
