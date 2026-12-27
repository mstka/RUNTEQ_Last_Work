# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
Rails.application.config.filter_parameters += [
  :passw, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc
]

# Slackの投稿本文をログに残さない（eventの中に本文が入って届く）
Rails.application.config.filter_parameters += [ /\Aevent\z/, /\Atext\z/, /\Ablocks\z/, /\Acontent\z/ ]
