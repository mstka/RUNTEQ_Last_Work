namespace :trial_data do
  desc "試行で取り込んだ質問・回答・指名先・話題・資料・メンバー・利用者をすべて削除する"
  task delete: :environment do
    puts "次のデータをすべて削除します。元に戻せません。"
    TrialData.counts.each { |name, count| puts "  #{name}: #{count}件" }
    print "続けるには「削除する」と入力してください: "

    abort("中止しました") unless $stdin.gets.to_s.strip == "削除する"

    TrialData.delete_all
    puts "削除しました"
  end
end
