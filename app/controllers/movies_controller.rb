class MoviesController < ApplicationController
  def index
    @movies = Movie.all
  end

  def show
    @movie = Movie.find(params[:id])
    @showtimes = @movie.showtimes
                       .includes(:auditorium)
                       .where("starts_at > ?", Time.current)
                       .order(:starts_at)
  end
end
