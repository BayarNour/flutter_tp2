import 'package:flutter/material.dart';
import 'package:number_to_words_english/number_to_words_english.dart';
// pour l’anglais
// Pour l’arabe, Flutter n’a pas de package officiel, donc on va écrire une fonction simple pour les unités/dizaines

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final TextEditingController _controller = TextEditingController();
  String _result = "";

  // ---- Convertir en anglais ----
  String convertToEnglish(double number) {
    int beforeDecimal = number.truncate();
    int afterDecimal = ((number - beforeDecimal) * 100).round();

    String result = NumberToWordsEnglish.convert(beforeDecimal);

    if (afterDecimal > 0) {
      result += " point ${NumberToWordsEnglish.convert(afterDecimal)}";
    }
    return result;
  }
  String convertToArabic(double number) {
    final units = [
      "صفر",
      "واحد",
      "اثنان",
      "ثلاثة",
      "أربعة",
      "خمسة",
      "ستة",
      "سبعة",
      "ثمانية",
      "تسعة"
    ];

    final tens = [
      "",
      "عشرة",
      "عشرون",
      "ثلاثون",
      "أربعون",
      "خمسون",
      "ستون",
      "سبعون",
      "ثمانون",
      "تسعون"
    ];

    final hundreds = [
      "",
      "مائة",
      "مائتان",
      "ثلاثمائة",
      "أربعمائة",
      "خمسمائة",
      "ستمائة",
      "سبعمائة",
      "ثمانمائة",
      "تسعمائة"
    ];

    String convertBelowThousand(int n) {
      if (n < 10) {
        return units[n];
      } else if (n < 20) {
        if (n == 10) return "عشرة";
        if (n == 11) return "أحد عشر";
        if (n == 12) return "اثنا عشر";
        return "${units[n % 10]} عشر";
      } else if (n < 100) {
        int unit = n % 10;
        int ten = n ~/ 10;
        if (unit == 0) return tens[ten];
        return "${units[unit]} و ${tens[ten]}";
      } else {
        int hundred = n ~/ 100;
        int remainder = n % 100;
        String result = hundreds[hundred];
        if (remainder > 0) {
          result += " و ${convertBelowThousand(remainder)}";
        }
        return result;
      }
    }

    // Partie entière
    int beforeDecimal = number.truncate();
    String result = convertBelowThousand(beforeDecimal);

    // Partie décimale avec arrondi
    String numStr = number.toString();
    List<String> parts = numStr.split(".");
    if (parts.length > 1) {
      String decimalStr = parts[1];

      // On prend seulement les 2 premiers chiffres, on arrondit selon le 3ème chiffre
      int afterDecimal = 0;
      if (decimalStr.length == 1) {
        afterDecimal = int.parse(decimalStr) * 10; // ex: 0.5 → 50
      } else {
        int firstTwo = int.parse(decimalStr.substring(0, 2));
        int thirdDigit = decimalStr.length > 2 ? int.parse(decimalStr[2]) : 0;
        if (thirdDigit >= 5) firstTwo += 1; // arrondi
        afterDecimal = firstTwo;
      }

      result += " فاصل ${convertBelowThousand(afterDecimal)}";
    }

    return result;
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Number To Words"),
          backgroundColor: Colors.blue,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Enter a number:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: _controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: "enter a number",
                ),
              ),
              const SizedBox(height: 20),

              // Boutons empilés verticalement
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        double? value = double.tryParse(_controller.text);
                        if (value != null) {
                          _result = convertToArabic(value);
                        } else {
                          _result = "رقم غير صالح";
                        }
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow, // fond jaune
                    ),
                    child: const Text("Convert in Arabic"),
                  ),
                  const SizedBox(height: 10), // espace entre les boutons
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        double? value = double.tryParse(_controller.text);
                        if (value != null) {
                          _result = convertToEnglish(value);
                        } else {
                          _result = "Invalid number";
                        }
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow, // fond jaune
                    ),
                    child: const Text("Convert in English"),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              Text(
                _result,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
