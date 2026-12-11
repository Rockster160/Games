# mkdir -p ~/dict
# curl -o ~/dict/words_modern.txt https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt
# wc -l ~/dict/words_modern.txt # About 370k lines

# require "/Users/zoro/code/games/dictionary.rb"

class Dictionary
  class << self

    def lookup(word)
      words[word.downcase] || false
    end

    def words_at_length(n)
      words.select { |word| word.length == n.to_i }
    end

    def words
      # @@_dictionary ||= File.read("/usr/share/dict/words").downcase.split("\n")
      @@_dictionary ||= File.read("/Users/zoro/dict/words_modern.txt").downcase.split("\n")
    end

    def frequency(str)
      case str.length
      when 1 then unigrams(:data)[str.upcase] || 0
      when 2 then bigrams(:data)[str.upcase] || 0
      when 3 then trigrams(:data)[str.upcase] || 0
      when 4 then quadgrams(:data)[str.upcase] || 0
      when 5 then quintgrams(:data)[str.upcase] || 0
      end
    end

    def unigrams(get=:words)
      @@_unigrams ||= freq_data("/Users/zoro/code/games/english_letter_frequency.txt")
      get == :words ? @@_unigrams.keys : @@_unigrams
    end

    def bigrams(get=:words)
      @@_bigrams ||= freq_data("/Users/zoro/code/games/english_bigrams.txt")
      get == :words ? @@_bigrams.keys : @@_bigrams
    end

    def trigrams(get=:words)
      @@_trigrams ||= freq_data("/Users/zoro/code/games/english_trigrams.txt")
      get == :words ? @@_trigrams.keys : @@_trigrams
    end

    def quadgrams(get=:words)
      @@_quadgrams ||= freq_data("/Users/zoro/code/games/english_quadgrams.txt")
      get == :words ? @@_quadgrams.keys : @@_quadgrams
    end

    def quintgrams(get=:words)
      @@_quintgrams ||= freq_data("/Users/zoro/code/games/english_quintgrams.txt")
      get == :words ? @@_quintgrams.keys : @@_quintgrams
    end

    def freq_data(filename)
      File.read(filename).split("\n").to_h { |line| line.split(" ").then { |word, freq| [word.upcase, freq.to_f] } }
    end
  end
end
