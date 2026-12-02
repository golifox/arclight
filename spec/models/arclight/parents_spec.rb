# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::Parents do
  let(:document) do
    SolrDocument.new(
      parent_ids_ssim: %w[abc123 abc123_def abc123_ghi],
      parent_unittitles_ssm: %w[ABC123 DEF GHI],
      ead_ssi: 'abc123',
      _root_: 'abc123',
      parent_levels_ssm: %w[collection]
    )
  end

  let(:empty_document) { SolrDocument.new }
  let(:good_instance) { described_class.from_solr_document(document) }

  describe '.from_solr_document' do
    context 'with good data' do
      it 'returns an instance of itself' do
        expect(good_instance).to be_an described_class
      end

      it 'values are appropriately set' do
        expect(good_instance.ids).to eq %w[abc123 abc123_def abc123_ghi]
        expect(good_instance.labels).to eq %w[ABC123 DEF GHI]
        expect(good_instance.levels).to eq %w[collection]
      end
    end

    context 'without an EAD ID' do
      let(:document) do
        SolrDocument.new(
          parent_ids_ssim: %w[abc123 abc123_def],
          parent_unittitles_ssm: %w[ABC123 DEF],
          parent_levels_ssm: %w[collection]
        )
      end

      it 'builds the parents' do
        expect(good_instance.as_parents.map(&:id)).to eq %w[abc123 abc123_def]
      end
    end

    context 'with no data' do
      it 'returns an instance of itself' do
        expect(described_class.from_solr_document(empty_document)).to be_an described_class
      end
    end
  end

  describe '#as_parents' do
    context 'with good data' do
      it 'returns an array' do
        expect(good_instance.as_parents).to be_an Array
      end

      it 'the array length equals ids length' do
        expect(good_instance.as_parents.length).to eq good_instance.ids.length
      end

      it 'each item in array is an Arclight::Parent' do
        expect(good_instance.as_parents).to all(be_an(Arclight::Parent))
      end

      it 'the containing parents have the correct data' do
        expect(good_instance.as_parents.first.id).to eq 'abc123'
        expect(good_instance.as_parents.first.label).to eq 'ABC123'
        expect(good_instance.as_parents.first.level).to eq 'collection'
      end
    end

    context 'with no data' do
      it 'returns an empty array' do
        expect(described_class.new(ids: [], labels: [], levels: '').as_parents).to eq []
      end
    end
  end
end
