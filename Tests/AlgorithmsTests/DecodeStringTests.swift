import Testing
@testable import algorithms

struct DecodeStringTests {
    @Test func emptyInputReturnsEmptyString() {
        #expect(DecodeString().decodeString("") == "")
    }

    @Test func plainTextIsUnchanged() {
        #expect(DecodeString().decodeString("hello") == "hello")
    }

    @Test func repeatsEntireGroup() {
        #expect(DecodeString().decodeString("3[ab]") == "ababab")
    }

    @Test func adjacentGroupsUseIndependentCounts() {
        #expect(DecodeString().decodeString("3[a]2[bc]") == "aaabcbc")
    }

    @Test func preservesTextAroundAndBetweenGroups() {
        #expect(DecodeString().decodeString("x2[a]y1[bc]z") == "xaaybcz")
    }

    @Test func expandsNestedGroupsBeforeRepeatingOuterText() {
        #expect(DecodeString().decodeString("2[a3[b]c]") == "abbbcabbbc")
    }

    @Test func readsMultiDigitCounts() {
        #expect(DecodeString().decodeString("12[a]") == "aaaaaaaaaaaa")
    }

    @Test func unmatchedClosingBracketReturnsEmptyString() {
        #expect(DecodeString().decodeString("abc]") == "")
    }
}
