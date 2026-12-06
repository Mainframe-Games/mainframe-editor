using MainframeEngine.Benchmarks;

// Examples:
//   dotnet run -c Release --project Tests/MainframeEngine.Editor.Benchmarks -- --filter '*'
//   ... -- --filter '*' --baseline-compare Tests/MainframeEngine.Editor.Benchmarks/baseline.json
//   ... -- --filter '*' --baseline-write Tests/MainframeEngine.Editor.Benchmarks/baseline.json
return BenchmarkHost.Run(args);
