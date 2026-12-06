# Task 20 — Developer A vs. Developer B
## 1. Same result?
Rows returned by A: 419597 Rows returned by B: 419597 How I proved they are identical: ___


## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)


## 3. Operators (every operator: what it does, why SQL Server chose it)
Gather Streams: Combines parallel workers' results.

Sort: Orders results by StudentNumber and Id.

Left Semi Join: Returns students with matching enrollments.

Adaptive Join (Hash Match): Performs the join at runtime.

Index Scan: Reads the indexes of StudentProfiles and Enrollments.

Index Seek: Alternative operation, but not executed (ActualExecutions = 0)


## 4. Duplicate enrollments (where each plan removes them)
Developer A: DISTINCT removes duplicate students caused by multiple enrollments. 
The actual plan uses Left Semi Join so no separate duplicate-removal operator appears.

Developer B: EXISTS naturally returns each student once regardless of enrollment count.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
Index Seek: Alternative on Enrollments, not executed.

Index Scan: On StudentProfiles and Enrollments in both plans.

Sort: In both plans for order by.

Table Scan - Aggregate: Not present.



## 6. STATISTICS IO and TIME
[![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)](screenshots/03-dev-a-statistics-io-time.png)

[![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)](screenshots/04-dev-b-statistics-io-time.png)

## 7. Five runs after warm-up

| Run | Order | A elapsed (ms) | B elapsed (ms) |
|-----|-------|----------------|----------------|
| 1   | A ? B |       2180     |     2389       |
| 2   | B ? A |       2200     |     2170       |
| 3   | A ? B |       2094     |     2153       |
| 4   | B ? A |       2176     |     2277       |
| 5   | A ? B |       2126     |     2191       |
| Avg |       |       2155.2   |     2236       |


## 8. Comparison
|       Metric              |      Developer A                    |              Developer B            |
|---------------------------|-------------------------------------|-------------------------------------|
| Returned rows             |          419,597                    |             419,597                 |
| Logical reads             |          20,262                     |              20,262                 |
| Physical reads            |            0                        |                 0                   |
| Average CPU time (ms)     |          1,396.2                    |               1,409.6               |
| Average elapsed time (ms) |          2,155.2                    |                2,236                |
| Main logical operators    |Left Semi Join, Sort, Gather Streams | Left Semi Join, Sort, Gather Streams|
| Main physical operators   | Adaptive Join (actual Hash Match), Sort, Parallelism, Index Scan|Adaptive Join (actual Hash Match), Sort, Parallelism, Index Scan |
| Estimated subtree cost    |          16.1275                    |                 16.1273             |
| Final conclusion          |     faster in this test             |           slower in this test       |

## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?

Both queries returned the same number of rows.
Both queries performed the same number of logical reads.
Developer A achieved a slightly lower average CPU time and elapsed time.
Developer A was approximately 3.6% faster based on average elapsed time.