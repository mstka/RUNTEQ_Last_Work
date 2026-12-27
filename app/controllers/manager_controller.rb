# ログインした管理職だけが開ける画面の親クラス
class ManagerController < ApplicationController
  before_action :require_login
end
