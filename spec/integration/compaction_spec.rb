# frozen_string_literal: true

RSpec.describe "parsing after gc compaction" do
  let(:script) {
    <<~'RUBY'
      require "llhttp"

      class Delegate < LLHttp::Delegate
        def on_header_field(_)
        end
      end

      # Build in a separate frame so the delegate is only reachable through the parser.
      #
      def build
        LLHttp::Parser.new(Delegate.new, type: :response)
      end

      10.times do
        parser = build

        GC.verify_compaction_references(expand_heap: true, toward: :empty)

        parser << "HTTP/1.1 200 OK\r\nX-Test: yes\r\n\r\n"
      end

      print "survived"
    RUBY
  }

  let(:load_paths) {
    $LOAD_PATH.flat_map { |path| ["-I", path] }
  }

  # Runs in a child process because failing can crash the interpreter. Earlier
  # versions of Ruby do not move the delegate, so the failure cannot be reproduced.
  #
  it "calls the delegate", skip: RUBY_VERSION < "3.3" && "compaction does not move the delegate before Ruby 3.3" do
    output = IO.popen([RbConfig.ruby, *load_paths, "-e", script], err: %i[child out], &:read)

    expect($?).to be_success, "child process failed:\n#{output}"
    expect(output).to include("survived")
  end
end
