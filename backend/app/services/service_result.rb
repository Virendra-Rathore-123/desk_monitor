module ServiceResult
  Result = Struct.new(:success?, :record, :errors, keyword_init: true) do
    def self.success(record: nil)
      new(success?: true, record: record, errors: [])
    end

    def self.failure(errors:)
      new(success?: false, record: nil, errors: Array(errors))
    end
  end
end
