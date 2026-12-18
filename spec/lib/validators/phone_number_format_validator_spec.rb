require "spec_helper"

module Test
  PhoneNumberFormatValidatable = Struct.new(:phone_number) do
    include ActiveModel::Validations

    validates :phone_number, phone_number_format: true
  end
end

RSpec.describe PhoneNumberFormatValidator, type: :model do
  subject { model.valid? }

  let(:model) { Test::PhoneNumberFormatValidatable.new(phone_number) }

  shared_examples_for 'valid phone number' do |phone_number|
    context "phone_number is '#{phone_number}'" do
      let(:phone_number) { phone_number }

      it { is_expected.to be true }
    end
  end

  shared_examples_for 'invalid phone number' do |phone_number|
    context "phone_number is '#{phone_number}'" do
      let(:phone_number) { phone_number }

      it { is_expected.to be false }
    end
  end

  # ハイフンなし（合計10〜11桁）
  it_behaves_like 'valid phone number', '0412345678'
  it_behaves_like 'valid phone number', '09012345678'

  # ハイフンあり（合計10〜11桁）
  it_behaves_like 'valid phone number', '04-1234-5678'
  it_behaves_like 'valid phone number', '03-1234-5678'
  it_behaves_like 'valid phone number', '090-1234-5678'
  it_behaves_like 'valid phone number', '090-12345678'
  it_behaves_like 'valid phone number', '010-12345678'
  it_behaves_like 'valid phone number', '0120-123-456'

  # 合計の桁数が足りない
  it_behaves_like 'invalid phone number', '041234567'
  it_behaves_like 'invalid phone number', '04-1234-567'
  it_behaves_like 'invalid phone number', '04-1234567'
  it_behaves_like 'invalid phone number', '09-1234567'
  it_behaves_like 'invalid phone number', '05-3456-123'
  it_behaves_like 'invalid phone number', '00-0-0'

  # 合計の桁数が多い
  it_behaves_like 'invalid phone number', '012345678901'
  it_behaves_like 'invalid phone number', '01234-1234-1234'

  # ハイフンの位置が不正
  it_behaves_like 'invalid phone number', '0901234-5678'
  it_behaves_like 'invalid phone number', '043456-123'
  it_behaves_like 'invalid phone number', '090-1234-5678-'
  it_behaves_like 'invalid phone number', '090--12345678'

  # 先頭が0でない
  it_behaves_like 'invalid phone number', '1401234-5678'
  it_behaves_like 'invalid phone number', '2222222'

  context 'phone_number is nil' do
    let(:phone_number) { nil }

    it { is_expected.to be true }
  end

  context 'phone_number is empty' do
    let(:phone_number) { '' }

    it { is_expected.to be true }
  end
end
