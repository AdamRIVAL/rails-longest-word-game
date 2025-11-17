require 'open-uri'
require 'json'

class GamesController < ApplicationController
  def new
    @letters = Array.new(10) { ('A'..'Z').to_a.sample }
  end
  def score
    @guess = params[:guess]
    @letters = params[:letters].chars

    def letters_to_hash(letters)
      # un hash avec comme clés les lettres du array letters et comme valeur le nombre de fois où la lettre apparait
      frequency = {}
      letters.each do |letter|
        if frequency.key?(letter)
          frequency[letter] += 1
        else
          frequency[letter] = 1
        end
      end
      frequency
    end

    def guess_to_hash(guess)
      # un hash avec comme clés les lettres du guess et comme valeur le nombre de fois où la lettre apparait
      guess_h = {}
      guess.each do |letter|
        if guess_h.key?(letter)
          guess_h[letter] += 1
        else
          guess_h[letter] = 1
        end
      end
      guess_h
    end

    def in_grid?(guess, letters)
      guess = guess.upcase.chars
      frequency = letters_to_hash(letters)
      guess_h = guess_to_hash(guess)
      guess_h.each_key do |key|
        return false if frequency[key].nil? || guess_h[key] > frequency[key]
      end
      return true
    end

    def message(dictionary, test)
      return "Try to guess a word" if @guess == ""

      if dictionary["found"] == true && test == true
        @score = @guess.length
        "Congratulations! #{@guess.upcase} is a valid English word!"
      elsif test == false
        @score = 0
        "Sorry but #{@guess.upcase} can't be built out of #{@letters.join(",")}"
      else
        @score = 0
        "Sorry but #{@guess.upcase} does not seem to be a valid English word..."
      end
    end

    url = "https://dictionary.lewagon.com/#{@guess.downcase}"
    guess_serialized = URI.parse(url).read
    dictionary = JSON.parse(guess_serialized)
    test = in_grid?(@guess, @letters)
    @message = message(dictionary, test)
  end
end
