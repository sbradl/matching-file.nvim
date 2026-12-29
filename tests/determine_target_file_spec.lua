local determine_target_file = require("matching-file")._determine_target_file

local function assert_matching_file(expected_target, file)
	assert.are.same(
		vim.fs.abspath("testdata/" .. expected_target),
		determine_target_file(vim.fs.abspath("testdata/" .. file))
	)
end

describe("matching-file.determine_target_file", function()
	describe("typescript", function()
		describe("given spec file", function()
			it("should return matching ts file", function()
				assert_matching_file("ts/test.ts", "ts/test.spec.ts")
			end)
		end)

		describe("given ts file", function()
			it("should return matching spec file", function()
				assert_matching_file("ts/test.spec.ts", "ts/test.ts")
			end)
		end)
	end)

	describe("go", function()
		describe("given test file", function()
			it("should return matching go file", function()
				assert_matching_file("go/test.go", "go/test_test.go")
			end)
		end)

		describe("given go file", function()
			it("should return matching test file", function()
				assert_matching_file("go/test_test.go", "go/test.go")
			end)
		end)
	end)

	describe("c#", function()
		describe("given test file", function()
			it("should return matching cs file", function()
				assert_matching_file("cs/Project/Class.cs", "cs/Project.Test/ClassTest.cs")
				assert_matching_file("cs/Project/Namespace/Class2.cs", "cs/Project.Test/Namespace/Class2Test.cs")
			end)
		end)

		describe("given cs file", function()
			it("should return matching test file", function()
				assert_matching_file("cs/Project.Test/ClassTest.cs", "cs/Project/Class.cs")
				assert_matching_file("cs/Project.Test/Namespace/Class2Test.cs", "cs/Project/Namespace/Class2.cs")
			end)
		end)

		describe("given a test file ending in Tests.cs", function()
			it("should match in both directions", function()
				assert_matching_file("cs/Library/Plural.cs", "cs/Library.Tests/PluralTests.cs")
				assert_matching_file("cs/Library.Tests/PluralTests.cs", "cs/Library/Plural.cs")
			end)
		end)

		describe("given a file without a test suffix in a test project", function()
			it("should return nil", function()
				assert.is_nil(determine_target_file(vim.fs.abspath("testdata/cs/Library.Tests/Helper.cs")))
			end)
		end)

		describe("given a .Tests project", function()
			it("should return matching cs file", function()
				assert_matching_file("cs/Library/Class.cs", "cs/Library.Tests/ClassTest.cs")
				assert_matching_file("cs/Library/Namespace/Class2.cs", "cs/Library.Tests/Namespace/Class2Test.cs")
			end)

			it("should return matching test file", function()
				assert_matching_file("cs/Library.Tests/ClassTest.cs", "cs/Library/Class.cs")
				assert_matching_file("cs/Library.Tests/Namespace/Class2Test.cs", "cs/Library/Namespace/Class2.cs")
			end)

			it("should target the existing project when the test file is missing", function()
				assert_matching_file("cs/Library.Tests/UntestedTests.cs", "cs/Library/Untested.cs")
			end)
		end)
	end)
end)
