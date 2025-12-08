module ArticlesHelper
  def calculate_reading_time(content)
    words_per_minute = 200
    word_count = content.to_s.split.size
    reading_time = (word_count / words_per_minute.to_f).ceil
    reading_time < 1 ? 1 : reading_time
  end
end

