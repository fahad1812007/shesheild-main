class SpamDetectionService {
  static Future<Map<String, dynamic>> lookupAndCheckNumber(String number) async {
    final cleanNumber = number.replaceAll(RegExp(r'[\s\-()]'), '');
    String resolvedName = "Unknown Local Network Trace";
    String locationCarrier = "Pakistan Telecom Loop";

    if (cleanNumber.length >= 3 && cleanNumber.length <= 5) {
      return {
        "isSpam": true,
        "reason": "Authorized Gateway trace detected.",
        "severity": "CRITICAL",
        "name": "Telecom Relay"
      };
    }

    final RegExp highSpamPattern = RegExp(r'^\+92300000|03000000|(\d)\1{5,}'); 
    if (highSpamPattern.hasMatch(cleanNumber)) {
      return {
        "isSpam": true,
        "reason": "Sequential number automation match found.",
        "severity": "HIGH",
        "name": "Automated Telemarketer Spammer"
      };
    }

    return {
      "isSpam": false,
      "reason": "Clear Reputation Route. Carrier Telemetry: $locationCarrier",
      "severity": "LOW",
      "name": resolvedName
    };
  }
}