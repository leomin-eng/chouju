require "rails_helper"

# 項目名の翻訳漏れ(英語表示)を防ぐ。
RSpec.describe "項目名の日本語表示", type: :model do
  {
    Appointment => %i[title scheduled_at institution_name status notes],
    MedicalCheckup => %i[checkup_date institution_name notes]
  }.each do |model, attributes|
    attributes.each do |attribute|
      it "#{model}.#{attribute} は日本語で表示される" do
        expect(model.human_attribute_name(attribute)).to match(/\p{Han}|\p{Hiragana}|\p{Katakana}/)
      end
    end
  end
end
