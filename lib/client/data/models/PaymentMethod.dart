enum PaymentMethod{
  tm,
  qr,
}

String paymentMethodToString(PaymentMethod m){
  switch (m){
    case PaymentMethod.tm: return "TM";
    case PaymentMethod.qr: return "QR";
    default: return "TM";
  }
}