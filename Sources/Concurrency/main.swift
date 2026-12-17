import Foundation

// or just call directly
// await testDispatch

switch CommandLine.arguments.dropFirst().first {
case "gcd":
  await testDispatch()
case "async":
  await testAsync()
case "blocking":
  print("Active processors: \(ProcessInfo.processInfo.activeProcessorCount)")
  await testAsyncBlocking()
case "isolation":
  await testActorIsolation()
case "async_sequence":
  try await testAsyncWriter()
case "cooperative_pool":
  await testOrdering()
case "cooperative_pool_global_actor":
  await testGlobalActorOrdering()
default:
  print("Usage: swift run Concurrency [gcd|async|blocking|isolation]")
}
