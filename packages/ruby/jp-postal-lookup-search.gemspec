# frozen_string_literal: true

require_relative "lib/jp_postal_lookup_search/version"

Gem::Specification.new do |spec|
  spec.name = "jp-postal-lookup-search"
  spec.version = JpPostalLookupSearch::VERSION
  spec.authors = ["Justin Ang"]
  spec.email = ["justinang13@gmail.com"]

  spec.summary = "Japanese postal code and address lookup with partial matching and normalization."
  spec.homepage = "https://github.com/justin8502/jp-postal-lookup-search"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/justin8502/jp-postal-lookup-search"
  spec.metadata["github_repo"] = "https://github.com/justin8502/jp-postal-lookup-search"

  # Uncomment the line below to require MFA for gem pushes.
  # This helps protect your gem from supply chain attacks by ensuring
  # no one can publish a new version without multi-factor authentication.
  # See: https://guides.rubygems.org/mfa-requirement-opt-in/
  # spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .rubocop.yml])
    end
  end

  spec.files += Dir.glob("lib/jp_postal_lookup_search/data/*.json")
  spec.files.uniq!
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Development dependencies
  spec.add_development_dependency "benchmark"
  spec.add_development_dependency "irb"
  spec.add_development_dependency "rake", ">= 13.0"
  spec.add_development_dependency "rspec"
  spec.add_development_dependency "rubocop"
end
