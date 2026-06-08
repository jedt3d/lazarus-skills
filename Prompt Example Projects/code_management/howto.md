# Prompt Example: Optimization & Performance / การปรับแต่งประสิทธิภาพ

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal benchmark program that compares string concatenation using the standard '+' operator in a loop versus using TStringBuilder from SysUtils.
Run it for 50,000 iterations.
Measure the elapsed time in milliseconds for each run using DateUtils.MilliSecondsBetween.
Explain the performance results in terms of heap allocations.
```

## Results Obtained / ผลลัพธ์ที่ได้
The program StringBuilderBenchmark.lpr compiled successfully.
```
String Concatenation Performance Benchmark
-----------------------------------------
Running iterations: 50000
Standard Concat: 156 ms (Length: 50000)
StringBuilder: 2 ms (Length: 50000)
```
TStringBuilder is more than 70 times faster than standard concatenation for large loop cycles.

## Issues Encountered / ปัญหาที่พบ
1.  **Small Loop Fallacy**: For less than 1,000 iterations, standard string concatenation is fast enough and does not show clear performance gains. The benchmark requires larger counts (ITERATIONS = 50000) to highlight heap thrashing.
2.  **RTL Units**: TStringBuilder is included in SysUtils unit in FPC 3.0+. Older legacy units did not support it.

## Key Takeaways / สิ่งที่ควรทราบ
- Standard string concatenation (S := S + 'A') allocates new memory on the heap and copies old bytes every iteration, leading to O(N^2) memory copying.
- TStringBuilder dynamically grows its internal buffer capacity exponentially, bringing allocations down to O(log N).
