require "rails_helper"

RSpec.describe "public のエラーページ(静的HTML)" do
  pages = %w[400.html 404.html 406-unsupported-browser.html 422.html 500.html]

  pages.each do |name|
    describe name do
      let(:html) { Rails.public_path.join(name).read }

      it "日本語の単一HTML文書で、トップへの導線がある" do
        expect(html.scan("<html").size).to eq 1
        expect(html).to include('lang="ja"')
        expect(html).to include("ChouJu")
        expect(html).to include("トップページへ戻る")
      end

      it "Railsの既定の英語文が残っていない" do
        expect(html).not_to match(/The page you were looking for|The change you wanted|Your browser is not supported|maybe you tried to change something/i)
      end
    end
  end
end
