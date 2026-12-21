import Testing
@testable import algorithms

struct InstantRunoffVotingTests {
    private let voting = InstantRunoffVoting()

    @Test func noBallotsReturnsNil() {
        #expect(voting.findWinner([]) == nil)
    }

    @Test func soleCandidateWins() {
        #expect(voting.findWinner([["A"]]) == "A")
    }

    @Test func firstPreferenceMajorityWins() {
        let ballots = [["A", "B"], ["B", "A"], ["B", "A"]]
        #expect(voting.findWinner(ballots) == "B")
    }

    @Test func transfersLowestCandidatesVoteInExample() {
        let ballots = [
            ["A", "B", "C"],
            ["A", "C", "B"],
            ["B", "A", "C"],
            ["B", "C", "A"],
            ["C", "B", "A"]
        ]

        #expect(voting.findWinner(ballots) == "B")
    }

    @Test func exactlyHalfDoesNotWin() {
        let ballots = [
            ["A", "B", "C"],
            ["A", "C", "B"],
            ["B", "C", "A"],
            ["C", "B", "A"]
        ]

        // B transfers to C, then A loses the two-way tie.
        #expect(voting.findWinner(ballots) == "C")
    }

    @Test func eliminatesAlphabeticallyFirstRegardlessOfBallotOrder() {
        let ballots = [
            ["C", "A", "B"],
            ["B", "C", "A"],
            ["A", "B", "C"]
        ]

        #expect(voting.findWinner(ballots) == "B")
        #expect(voting.findWinner(Array(ballots.reversed())) == "B")
    }

    @Test func skipsPreviouslyEliminatedPreferences() {
        let ballots = [
            ["A", "B", "C", "D"],
            ["B", "A", "C", "D"],
            ["C", "B", "D", "A"],
            ["C", "D", "B", "A"],
            ["D", "C", "B", "A"],
            ["D", "C", "A", "B"]
        ]

        // A transfers to B. All three tie, then both A and B ballots go to C.
        #expect(voting.findWinner(ballots) == "C")
    }
}
