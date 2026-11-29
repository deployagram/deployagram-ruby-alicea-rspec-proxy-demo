RSpec.describe "LoadConfigTest" do
  let(:email) { "reader@example.com" }

  it "loadsConfigAfterARecommendationAndShowsWorld" do
    given_a_book_has_been_recommended

    when_the_config_is_loaded_after_the_recommendation

    then_alice_messager_is_sent_hello
    then_the_reply_is_world
  end

  it "loadsConfigWithNoRecommendationAndShowsTheReply" do
    when_the_config_is_loaded_without_a_recommendation

    then_alice_messager_is_sent_no_body
    then_the_reply_is_the_refusal
  end

  def given_a_book_has_been_recommended
    app_a.recommend_book(email)
    Doubles.clear
  end

  def when_the_config_is_loaded_after_the_recommendation
    @reply = app_a.load_config(after_recommendation: true)
  end

  def when_the_config_is_loaded_without_a_recommendation
    @reply = app_a.load_config(after_recommendation: false)
  end

  def then_alice_messager_is_sent_hello
    expect(Doubles.received[:alice_messager_bodies]).to eq([{ "message" => "Hello" }])
  end

  def then_alice_messager_is_sent_no_body
    expect(Doubles.received[:alice_messager_bodies]).to eq([""])
  end

  def then_the_reply_is_world
    expect([@reply.status, @reply.message]).to eq([200, "World"])
  end

  def then_the_reply_is_the_refusal
    expect([@reply.status, @reply.message]).to eq([400, "Is someone there?"])
  end
end
