import Foundation

// Intentionally blocks a worker thread for demonstration only.
func blockingWork(_ seconds: UInt32) {
  sleep(seconds)
}
