require "uri"

RSpec.describe "RecommendBookTest" do
  let(:email) { "reader@example.com" }

  it "recommendsABookFromBookOverflow" do
    when_a_book_is_recommended

    then_the_book_is_the_one_bookoverflow_sends
    then_bookoverflow_was_asked_about_the_email
  end

  def when_a_book_is_recommended
    @book = app_a.recommend_book(email)
  end

  def then_the_book_is_the_one_bookoverflow_sends
    expect(@book).to eq(Doubles::BOOK)
  end

  def then_bookoverflow_was_asked_about_the_email
    expect(Doubles.received[:book_overflow_queries])
      .to eq(["/BookOverflow/suggestion?email=#{URI.encode_www_form_component(email)}"])
  end
end
