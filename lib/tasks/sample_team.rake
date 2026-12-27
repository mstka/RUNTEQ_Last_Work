namespace :sample_team do
  desc "架空のチームのデータを入れる。SAMPLE_DATA=off のときは削除する"
  task sync: :environment do
    if ENV["SAMPLE_DATA"] == "off"
      SampleTeam.delete!
      puts "架空のチームのデータを削除しました"
    else
      SampleTeam.load!
      puts "架空のチームのデータを入れました"
    end
  end
end
