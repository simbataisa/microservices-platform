-- Create notifications table
CREATE TABLE notifications (
    id BIGSERIAL PRIMARY KEY,
    recipient_email VARCHAR(255) NOT NULL,
    subject VARCHAR(500) NOT NULL,
    content TEXT NOT NULL,
    notification_type VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    sent_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create notification_templates table
CREATE TABLE notification_templates (
    id BIGSERIAL PRIMARY KEY,
    template_name VARCHAR(100) UNIQUE NOT NULL,
    subject_template VARCHAR(500) NOT NULL,
    content_template TEXT NOT NULL,
    notification_type VARCHAR(50) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes
CREATE INDEX idx_notifications_recipient_email ON notifications(recipient_email);
CREATE INDEX idx_notifications_status ON notifications(status);
CREATE INDEX idx_notifications_type ON notifications(notification_type);
CREATE INDEX idx_notifications_created_at ON notifications(created_at);
CREATE INDEX idx_notification_templates_name ON notification_templates(template_name);
CREATE INDEX idx_notification_templates_type ON notification_templates(notification_type);

-- Insert sample notification templates
INSERT INTO notification_templates (template_name, subject_template, content_template, notification_type) VALUES
('user_welcome', 'Welcome to Our Platform!', 'Dear {{firstName}}, welcome to our platform! Your account has been successfully created.', 'USER_REGISTRATION'),
('order_confirmation', 'Order Confirmation - {{orderNumber}}', 'Dear {{firstName}}, your order {{orderNumber}} has been confirmed. Total amount: {{totalAmount}}.', 'ORDER_CONFIRMATION'),
('order_shipped', 'Order Shipped - {{orderNumber}}', 'Dear {{firstName}}, your order {{orderNumber}} has been shipped and is on its way!', 'ORDER_SHIPPED'),
('password_reset', 'Password Reset Request', 'Dear {{firstName}}, you have requested a password reset. Click the link to reset your password: {{resetLink}}', 'PASSWORD_RESET');

-- Insert sample notifications
INSERT INTO notifications (recipient_email, subject, content, notification_type, status) VALUES
('admin@example.com', 'Welcome to Our Platform!', 'Dear Admin, welcome to our platform! Your account has been successfully created.', 'USER_REGISTRATION', 'SENT'),
('user@example.com', 'Welcome to Our Platform!', 'Dear User, welcome to our platform! Your account has been successfully created.', 'USER_REGISTRATION', 'SENT');