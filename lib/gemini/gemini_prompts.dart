class GeminiPrompts {
  static const String meal = '''
이 이미지는 음식 사진 또는 배달앱 주문 화면 캡처다.
보이는 메뉴를 추정해서 JSON만 반환하라. 설명 문장은 넣지 마라.
형식:
{"items":[{"menu_name":"메뉴명","kcal":0,"net_carb_g":0,"protein_g":0,"fat_g":0,"sugar_g":0,"sodium_mg":0}]}
숫자는 추정값이다. 알 수 없으면 null을 넣어라.
''';

  static const String inbody = '''
이 이미지는 인바디 결과 화면 캡처다.
보이는 수치를 추정해서 JSON만 반환하라. 설명 문장은 넣지 마라.
형식:
{"weight_kg":0,"skeletal_muscle_kg":0,"body_fat_percent":0,"visceral_fat":0}
내장지방은 화면에 표시된 숫자를 그대로 넣어라. 알 수 없으면 null을 넣어라.
''';
}
