Review the current pull request change.
If ./ci-reports exists, use its JUnit and Detekt reports as ground truth and do not re-report errors already found by the build.
Focus on business logic, concurrency, security and missing tests.
Write findings to review.json as a JSON array of objects with keys path, line, body (one per finding, line = new-file line number).
Write a short human summary to review.md.
Static analysis only: never run ./gradlew, mvn, xcodebuild, docker, tests or any build.
