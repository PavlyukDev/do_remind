class DecodeString {
  func decodeString(_ s: String) -> String {
    var currentString: String = ""
    var currentNumber: Int = 0
    var stack: [(Int, String)] = []
    for char in s {
      if let number = char.wholeNumberValue {
        currentNumber = currentNumber*10+number
      } else if char == "[" {
        stack.append((currentNumber, currentString))
        currentString = ""
        currentNumber = 0
      } else if char == "]" {
        guard let (number, prefix) = stack.popLast() else { return "" }
        currentString = prefix + String(repeating: currentString, count: number)
      } else {
        currentString.append(char)
      }
    }
    return currentString
  }
}
