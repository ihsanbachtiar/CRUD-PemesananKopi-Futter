import 'dart:io';
void main() async {
  var request = await HttpClient().getUrl(Uri.parse('http://127.0.0.1:3000/api/orders'));
  var response = await request.close();
  print('HTTP status \${response.statusCode}');
}
