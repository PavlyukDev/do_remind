//
//  LRUCacheTests.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 13.12.26.
//

import Testing
@testable import algorithms

struct LRUCacheTests {
    @Test func missingKeyReturnsMinusOne() {
        let cache = LRUCache(capacity: 2)

        #expect(cache.get(key: 1) == -1)
    }

    @Test func fillingToCapacityKeepsBothEntries() {
        let cache = LRUCache(capacity: 2)
        cache.put(key: 1, value: 10)
        cache.put(key: 2, value: 20)

        #expect(cache.get(key: 1) == 10)
        #expect(cache.get(key: 2) == 20)
    }

    @Test func readingAnEntryMakesItMostRecentlyUsed() {
        let cache = LRUCache(capacity: 2)
        cache.put(key: 1, value: 10)
        cache.put(key: 2, value: 20)

        #expect(cache.get(key: 1) == 10)

        cache.put(key: 3, value: 30)

        #expect(cache.get(key: 2) == -1)
        #expect(cache.get(key: 1) == 10)
        #expect(cache.get(key: 3) == 30)
    }

    @Test func updatingAnEntryMakesItMostRecentlyUsed() {
        let cache = LRUCache(capacity: 2)
        cache.put(key: 1, value: 10)
        cache.put(key: 2, value: 20)
        cache.put(key: 1, value: 11)
        cache.put(key: 3, value: 30)

        #expect(cache.get(key: 2) == -1)
        #expect(cache.get(key: 1) == 11)
        #expect(cache.get(key: 3) == 30)
    }

    @Test func capacityOneEvictsThePreviousEntry() {
        let cache = LRUCache(capacity: 1)
        cache.put(key: 1, value: 10)
        cache.put(key: 1, value: 11)

        #expect(cache.get(key: 1) == 11)
        #expect(cache.get(key: 1) == 11)

        cache.put(key: 2, value: 20)

        #expect(cache.get(key: 1) == -1)
        #expect(cache.get(key: 2) == 20)

        cache.put(key: 3, value: 30)

        #expect(cache.get(key: 2) == -1)
        #expect(cache.get(key: 3) == 30)
    }
}
