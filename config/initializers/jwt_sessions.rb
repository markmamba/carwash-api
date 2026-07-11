JWTSessions.algorithm   = 'HS256'
JWTSessions.signing_key = Rails.application.credentials.secret_key_base

# Token expiration times
JWTSessions.refresh_exp_time = 604800 # 7 days
JWTSessions.access_exp_time  = 3600   # 1 hour

# Store configuration based on environment
if Rails.env.development? || Rails.env.test?
  JWTSessions.token_store = :memory
else
  # JWT sessions is designed to work with redis-client, which is thread-safe with pooling
  # Let JWT sessions create its own RedisClient pool (high performance + thread safe)
  JWTSessions.token_store = :redis, {
    redis_host:      Rails.configuration.redis[:host],
    redis_port:      Rails.configuration.redis[:port],
    token_prefix:    'jwt/',
    # RedisClient options: https://github.com/redis-rb/redis-client
    password:        Rails.configuration.redis[:password],
    ssl:             Rails.configuration.redis[:ssl],
    db:              Rails.configuration.redis[:jwt_sessions_db],
    pool_size:       Integer(Rails.configuration.redis[:pool_size]), # JWT sessions will create RedisClient pool
    connect_timeout: Rails.configuration.redis[:connect_timeout],
    read_timeout:    Rails.configuration.redis[:read_timeout],
    write_timeout:   Rails.configuration.redis[:write_timeout]
  }
end
