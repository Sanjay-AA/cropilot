import React from 'react';
import { theme } from '../theme/theme';
import { USER_PROFILE } from '../data/mockData';

interface GreetingHeaderProps {
  onOpenNotifications: () => void;
  hasUnread?: boolean;
}

export const GreetingHeader: React.FC<GreetingHeaderProps> = ({
  onOpenNotifications,
  hasUnread = true,
}) => {
  return (
    <header
      style={{
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        padding: '14px 20px 10px',
      }}
    >
      <div style={{ display: 'flex', flexDirection: 'column', gap: '1px' }}>
        <span
          style={{
            fontSize: '11px',
            fontWeight: 500,
            lineHeight: '13.75px',
            color: theme.colors.textMuted,
          }}
        >
          {USER_PROFILE.greeting}
        </span>
        <span
          style={{
            fontSize: '14px',
            fontWeight: 700,
            lineHeight: '19.25px',
            letterSpacing: '-0.025em',
            color: theme.colors.textPrimary,
          }}
        >
          {USER_PROFILE.name}
        </span>
      </div>

      <button
        onClick={onOpenNotifications}
        aria-label="Notifications"
        style={{
          position: 'relative',
          width: 36,
          height: 36,
          borderRadius: theme.radii.pill,
          backgroundColor: theme.colors.white,
          border: `1px solid ${theme.colors.border}`,
          boxShadow: theme.shadows.subtle,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <img src={theme.icons.bell} alt="Notifications" style={{ width: 15, height: 15 }} />
        {hasUnread && (
          <span
            style={{
              position: 'absolute',
              top: 7,
              right: 8,
              width: 7,
              height: 7,
              borderRadius: '50%',
              backgroundColor: theme.colors.primary,
              border: '1.5px solid #FFFFFF',
            }}
          />
        )}
      </button>
    </header>
  );
};

interface SubScreenHeaderProps {
  title: string;
  subtitle?: string;
  onBack: () => void;
  rightSlot?: React.ReactNode;
}

export const SubScreenHeader: React.FC<SubScreenHeaderProps> = ({
  title,
  subtitle,
  onBack,
  rightSlot,
}) => {
  return (
    <header
      style={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        padding: '14px 20px 12px',
        backgroundColor: 'transparent',
      }}
    >
      <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
        <button
          onClick={onBack}
          aria-label="Go back"
          style={{
            width: 36,
            height: 36,
            borderRadius: theme.radii.pill,
            backgroundColor: theme.colors.white,
            border: `1px solid ${theme.colors.border}`,
            boxShadow: theme.shadows.subtle,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <img src={theme.icons.back} alt="Back" style={{ width: 18, height: 18 }} />
        </button>
        <div>
          <h1
            style={{
              fontFamily: theme.typography.fontDisplay,
              fontSize: '18px',
              fontWeight: 700,
              lineHeight: '22px',
              letterSpacing: '-0.025em',
              color: theme.colors.textPrimary,
            }}
          >
            {title}
          </h1>
          {subtitle && (
            <p
              style={{
                fontSize: '12px',
                color: theme.colors.textMuted,
                marginTop: '1px',
              }}
            >
              {subtitle}
            </p>
          )}
        </div>
      </div>
      {rightSlot}
    </header>
  );
};
