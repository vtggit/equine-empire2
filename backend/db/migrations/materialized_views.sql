

-- Create materialized view for user activity
CREATE MATERIALIZED VIEW user_activity AS
SELECT 
  user_id, 
  action, 
  timestamp
FROM 
  activity_log
WHERE 
  timestamp >= NOW() - INTERVAL '1 month';

-- Create indexes for the materialized view
CREATE INDEX idx_user_activity_user_id ON user_activity(user_id);
CREATE INDEX idx_user_activity_timestamp ON user_activity(timestamp);

