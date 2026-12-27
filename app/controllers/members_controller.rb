class MembersController < ManagerController
  def index
    @members = Member.by_name
  end

  def show
    @statistics = MemberStatistics.new(Member.find(params[:id]))
  end
end
