Fix the failing build for this pull request.
Use ./ci-reports (JUnit/Detekt logs from Garage) as ground truth.
Make the smallest correct change, then run ./gradlew test and iterate until it passes or you are blocked.
Do not commit; the workflow commits and pushes.
