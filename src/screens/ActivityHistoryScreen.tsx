import React, { useState } from 'react';
import { theme } from '../theme/theme';
import { SubScreenHeader } from '../components/TopBar';
import { USER_PROFILE } from '../data/mockData';

interface ActivityHistoryScreenProps {
  onBack: () => void;
  onOpenPlotDetails: () => void;
}

const INITIAL_ACTIVITIES = [
  {
    id: 'a1',
    title: 'Crop Doctor Leaf Scan',
    time: 'Nov 24, 2024 · 08:15 AM',
    badge: 'Scan Result #DR-9021',
    status: 'Canopy Status: 94% Optimal',
    desc: 'Checked for early blight & leaf spot. 94% healthy; no pathogenic symptoms detected.',
    footerLeft: 'AI Vision Diagnostic',
    footerRight: 'Verified Healthy',
  },
  {
    id: 'a2',
    title: 'Fertigation — NPK 19:19:19',
    time: 'Nov 21, 2024 · 07:00 AM',
    badge: 'Advisory #FB-882',
    status: 'Applied Successfully',
    desc: 'Liquid micronutrients via Venturi injection unit; dosages calibrated for flowering booster cycle.',
    footerLeft: 'Advisory #FB-882',
    footerRight: 'Applied Successfully',
  },
  {
    id: 'a3',
    title: 'Staking & Trellis Maintenance',
    time: 'Nov 15, 2024 · 09:00 AM',
    badge: 'Field Crew (4 Workers)',
    status: '● Completed',
    desc: 'Vigorous indeterminate tomato vines supported with natural bamboo stakes & biodegradable jute twines ahead of fruit set.',
    footerLeft: 'Field Crew (4 Workers)',
    footerRight: '● Completed',
  },
  {
    id: 'a4',
    title: 'Transplanting Seedlings',
    time: 'Oct 12, 2024 · 06:30 AM',
    badge: 'MILESTONE',
    status: 'Established',
    desc: '3,200 Arka Rakshak tomato saplings transplanted into prepared raised beds with silver-black reflective mulch film.',
    footerLeft: 'Target Yield: 45 MT / Acre',
    footerRight: 'Established',
  },
];

export const ActivityHistoryScreen: React.FC<ActivityHistoryScreenProps> = ({
  onBack,
  onOpenPlotDetails,
}) => {
  const [activities, setActivities] = useState(INITIAL_ACTIVITIES);

  const handleLogActivity = () => {
    setActivities((prev) => [
      {
        id: String(Date.now()),
        title: 'Drip Irrigation Cycle — Zone A',
        time: 'Just now',
        badge: 'NeuroIrrigation',
        status: '8.5 mm Delivered',
        desc: 'Automated drip irrigation cycle logged for Tomato (Flowering stage).',
        footerLeft: 'Zone A Telemetry',
        footerRight: '● Completed',
      },
      ...prev,
    ]);
  };

  return (
    <div style={{ paddingBottom: '28px' }}>
      <SubScreenHeader
        title="Activity History"
        subtitle={`${USER_PROFILE.farmName} · North Field`}
        onBack={onBack}
      />

      <div style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
        {/* Tab Switcher */}
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: '1fr 1fr',
            backgroundColor: theme.colors.bgSoft,
            padding: '4px',
            borderRadius: '12px',
          }}
        >
          <button
            onClick={onOpenPlotDetails}
            style={{
              padding: '7px',
              borderRadius: '9px',
              color: theme.colors.textMuted,
              fontSize: '12px',
              fontWeight: 500,
            }}
          >
            Overview
          </button>
          <button
            style={{
              padding: '7px',
              borderRadius: '9px',
              backgroundColor: theme.colors.white,
              color: theme.colors.primary,
              fontSize: '12px',
              fontWeight: 700,
              boxShadow: theme.shadows.subtle,
            }}
          >
            Activity History
          </button>
        </div>

        {/* Action Buttons */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <button
            style={{
              height: 40,
              borderRadius: '10px',
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.borderGray}`,
              fontSize: '11.5px',
              fontWeight: 600,
              color: theme.colors.textPrimary,
            }}
          >
            Export Log (PDF/CSV)
          </button>
          <button
            onClick={handleLogActivity}
            className="btn-primary"
            style={{ height: 40, fontSize: '12px' }}
          >
            ＋ Log Activity
          </button>
        </div>

        {/* Timeline Cards */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
          {activities.map((item) => (
            <div key={item.id} className="card-flat" style={{ padding: '14px' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: '8px' }}>
                <div>
                  <div style={{ fontSize: '13.5px', fontWeight: 700, color: theme.colors.textPrimary }}>
                    {item.title}
                  </div>
                  <div style={{ fontSize: '11px', color: theme.colors.textMuted, marginTop: '2px' }}>{item.time}</div>
                </div>
                <span
                  className="pill-badge"
                  style={{
                    backgroundColor: theme.colors.primaryTint,
                    color: theme.colors.primary,
                    fontSize: '10px',
                  }}
                >
                  {item.badge}
                </span>
              </div>

              <p style={{ fontSize: '12px', lineHeight: '17.5px', color: theme.colors.textSecondary, marginTop: '8px' }}>
                {item.desc}
              </p>

              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  marginTop: '10px',
                  paddingTop: '8px',
                  borderTop: `1px solid ${theme.colors.border}`,
                  fontSize: '11px',
                }}
              >
                <span style={{ color: theme.colors.textMuted }}>{item.footerLeft}</span>
                <span style={{ fontWeight: 600, color: theme.colors.primary }}>{item.footerRight}</span>
              </div>
            </div>
          ))}
        </div>

        <p style={{ fontSize: '10px', textAlign: 'center', color: theme.colors.textMuted, marginTop: '4px' }}>
          Timeline entries are prototype demonstration data for CROPILOT FarmBrain OS.
        </p>
      </div>
    </div>
  );
};
