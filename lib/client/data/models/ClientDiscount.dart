enum ClientDiscountLevel {
  silver,
  gold,
  diamond
}

class ClientDiscountPrice{
  final double percent;
  final double price;

  ClientDiscountPrice({
    required this.percent,
    required this.price,
  });
}

ClientDiscountPrice clientDiscountLevelToPrice(ClientDiscountLevel l) {
  switch (l) {
    case ClientDiscountLevel.silver: return ClientDiscountPrice(percent: 3, price: 50000);
    case ClientDiscountLevel.gold: return ClientDiscountPrice(percent: 5, price: 70000);
    case ClientDiscountLevel.diamond: return ClientDiscountPrice(percent: 10, price: 100000);
  }
}

ClientDiscountLevel clientPointToLevel(double p) {
  if (p <= 1000) {
    return ClientDiscountLevel.silver;
  } else if (p <= 10000) {
    return ClientDiscountLevel.gold;
  } else {
    return ClientDiscountLevel.diamond;
  }
}

String clientPointToString(double p){
  if (p <= 1000) {
    return "Bạc";
  } else if (p <= 10000) {
    return "Vàng";
  } else {
    return "Kim cương";
  }
}
