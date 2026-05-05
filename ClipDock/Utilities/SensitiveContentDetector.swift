import Foundation

public enum SensitiveContentDetector {
    public static func shouldSkip(_ text: String) -> Bool {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedText.isEmpty else { return true }

        if isShortNumericCode(trimmedText) {
            return true
        }

        if isLikelyCreditCardNumber(trimmedText) {
            return true
        }

        return false
    }

    private static func isShortNumericCode(_ text: String) -> Bool {
        let digits = text.filter(\.isNumber)
        return digits.count == text.count && (4...8).contains(digits.count)
    }

    private static func isLikelyCreditCardNumber(_ text: String) -> Bool {
        let digits = text.filter(\.isNumber)
        guard (13...19).contains(digits.count) else { return false }

        // Luhn catches common payment card numbers. More rules can be added here
        // later for passwords, API keys, bank data, or app-specific exclusions.
        return passesLuhnCheck(digits)
    }

    private static func passesLuhnCheck(_ digits: String) -> Bool {
        let reversedDigits = digits.reversed().compactMap { Int(String($0)) }
        guard reversedDigits.count == digits.count else { return false }

        let sum = reversedDigits.enumerated().reduce(0) { partialResult, pair in
            let (index, digit) = pair

            guard index.isMultiple(of: 2) == false else {
                return partialResult + digit
            }

            let doubled = digit * 2
            return partialResult + (doubled > 9 ? doubled - 9 : doubled)
        }

        return sum.isMultiple(of: 10)
    }
}
