import React, { useState } from 'react';
import { theme } from '../theme/theme';
import type { ScreenId } from '../types/navigation';
import { USER_PROFILE } from '../data/mockData';

interface MyFarmOverviewScreenProps {
  onNavigate: (screen: ScreenId) => void;
  onSelectPlot: (plotId: string) => void;
}

const SUB_TABS = ['Overview', 'Monitoring', 'Activities', 'Analytics'] as const;

export const MyFarmOverviewScreen: React.FC<MyFarmOverviewScreenProps> = ({
  onNavigate,
  onSelectPlot,
}) => {
  const [activeTab, setActiveTab] = useState<(typeof SUB_TABS)[number]>('Overview');
  const [activeZone, setActiveZone] = useState('Zone A · Tomato');

  const handleTabClick = (tab: (typeof SUB_TABS)[number]) => {
    if (tab === 'Activities') {
      onNavigate('activity-history');
      return;
    }
    setActiveTab(tab);
  };

  return (
    <div style={{ padding: '14px 16px 24px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
      {/* Top Brand Bar */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <img src={theme.icons.leaf} alt="" style={{ width: 20, height: 20 }} />
          <div>
            <div style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>CROPILOT</div>
            <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>Farm Management</div>
          </div>
        </div>
        <div style={{ display: 'flex', gap: '8px' }}>
          <button
            aria-label="Search"
            style={{
              width: 34,
              height: 34,
              borderRadius: theme.radii.pill,
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.border}`,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <img src={theme.icons.search} alt="" style={{ width: 17, height: 17 }} />
          </button>
          <button
            onClick={() => onNavigate('farm-registration')}
            aria-label="Farm Settings"
            style={{
              width: 34,
              height: 34,
              borderRadius: theme.radii.pill,
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.border}`,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <img src={theme.icons.settings} alt="" style={{ width: 17, height: 17 }} />
          </button>
        </div>
      </div>

      {/* Title + Log Activity */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div>
          <h1
            style={{
              fontSize: '26px',
              fontWeight: 600,
              lineHeight: '32px',
              letterSpacing: '-0.025em',
              color: theme.colors.textPrimary,
            }}
          >
            Your Farm
          </h1>
          <div style={{ display: 'flex', alignItems: 'center', gap: '4px', marginTop: '2px' }}>
            <span style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.textPrimary }}>
              {USER_PROFILE.farmName}
            </span>
            <span style={{ fontSize: '11px', color: theme.colors.textMuted }}>• {USER_PROFILE.farmLocation}</span>
          </div>
        </div>
        <button
          onClick={() => onNavigate('activity-history')}
          style={{
            padding: '8px 12px',
            borderRadius: theme.radii.pill,
            backgroundColor: theme.colors.primary,
            color: theme.colors.white,
            fontSize: '12px',
            fontWeight: 600,
            boxShadow: theme.shadows.subtle,
          }}
        >
          ＋ Log Activity
        </button>
      </div>

      {/* Sub-tabs */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(4, 1fr)',
          backgroundColor: theme.colors.bgSoft,
          padding: '4px',
          borderRadius: '12px',
        }}
      >
        {SUB_TABS.map((tab) => {
          const active = activeTab === tab;
          return (
            <button
              key={tab}
              onClick={() => handleTabClick(tab)}
              style={{
                padding: '7px 4px',
                borderRadius: '9px',
                backgroundColor: active ? theme.colors.white : 'transparent',
                color: active ? theme.colors.primary : theme.colors.textMuted,
                fontSize: '11.5px',
                fontWeight: active ? 700 : 500,
                boxShadow: active ? theme.shadows.subtle : 'none',
              }}
            >
              {tab}
            </button>
          );
        })}
      </div>

      {/* Registered Farm Card */}
      <div className="card-flat" style={{ padding: '14px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div>
            <div style={{ fontSize: '13.5px', fontWeight: 600, color: theme.colors.textPrimary }}>
              {USER_PROFILE.farmName}
            </div>
            <div style={{ fontSize: '11.5px', color: theme.colors.textMuted, marginTop: '2px' }}>
              {USER_PROFILE.farmLocation} · 4.5 acres · 3 active plots
            </div>
          </div>
          <span
            className="pill-badge"
            style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
          >
            Registered
          </span>
        </div>
        <div style={{ display: 'flex', gap: '12px', marginTop: '10px' }}>
          <button
            onClick={() => onNavigate('farm-registration')}
            style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.primary }}
          >
            View Details →
          </button>
          <button
            onClick={() => onNavigate('add-plot')}
            style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.textSecondary }}
          >
            ＋ Add Plot
          </button>
        </div>
      </div>

      {/* Overall Farm Health */}
      <div className="card-flat" style={{ padding: '14px', display: 'flex', alignItems: 'center', gap: '14px' }}>
        <div
          style={{
            width: 58,
            height: 58,
            borderRadius: '50%',
            border: `4px solid ${theme.colors.primary}`,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            fontSize: '17px',
            fontWeight: 700,
            color: theme.colors.primary,
            flexShrink: 0,
          }}
        >
          92%
        </div>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>
              Overall Farm Health
            </span>
            <span
              className="pill-badge"
              style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
            >
              Healthy
            </span>
          </div>
          <p style={{ fontSize: '11.5px', color: theme.colors.textMuted, marginTop: '3px' }}>
            Your registered farm is being monitored.
          </p>
        </div>
      </div>

      {/* Field Monitoring */}
      <div className="card-flat" style={{ padding: '14px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
          <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Field Monitoring</h2>
          <span style={{ fontSize: '10.5px', color: theme.colors.textMuted }}>Sample view</span>
        </div>

        <div style={{ display: 'flex', gap: '6px', overflowX: 'auto', marginBottom: '10px' }}>
          {['Zone A · Tomato', 'Zone B · Green Gram', 'Zone C · Maize'].map((z) => {
            const active = activeZone === z;
            return (
              <button
                key={z}
                onClick={() => setActiveZone(z)}
                style={{
                  padding: '5px 10px',
                  borderRadius: theme.radii.pill,
                  backgroundColor: active ? theme.colors.primaryTint : theme.colors.bgSoft,
                  color: active ? theme.colors.primary : theme.colors.textSecondary,
                  fontSize: '11px',
                  fontWeight: 600,
                  whiteSpace: 'nowrap',
                }}
              >
                {z}
              </button>
            );
          })}
        </div>

        <div
          style={{
            fontSize: '10px',
            fontWeight: 600,
            color: theme.colors.primary,
            backgroundColor: theme.colors.primaryTintSoft,
            padding: '5px 8px',
            borderRadius: '8px',
            marginBottom: '10px',
          }}
        >
          SAMPLE FIELD · No soil sensors connected
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '8px' }}>
          <div style={{ backgroundColor: theme.colors.bgSoft, padding: '10px', borderRadius: '10px' }}>
            <div style={{ fontSize: '10px', color: theme.colors.textMuted }}>Soil moisture</div>
            <div style={{ fontSize: '14px', fontWeight: 700, marginTop: '3px' }}>32%</div>
          </div>
          <div style={{ backgroundColor: theme.colors.bgSoft, padding: '10px', borderRadius: '10px' }}>
            <div style={{ fontSize: '10px', color: theme.colors.textMuted }}>Temperature</div>
            <div style={{ fontSize: '14px', fontWeight: 700, marginTop: '3px' }}>27.4°C</div>
          </div>
          <div style={{ backgroundColor: theme.colors.bgSoft, padding: '10px', borderRadius: '10px' }}>
            <div style={{ fontSize: '10px', color: theme.colors.textMuted }}>Crop status</div>
            <div style={{ fontSize: '13px', fontWeight: 700, color: theme.colors.primary, marginTop: '3px' }}>
              Healthy
            </div>
          </div>
        </div>
      </div>

      {/* Your Plots */}
      <div>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
          <h2 style={{ fontSize: '16px', fontWeight: 600, color: theme.colors.textPrimary }}>Your Plots</h2>
          <button
            onClick={() => onNavigate('add-plot')}
            style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.primary }}
          >
            ＋ Add Plot
          </button>
        </div>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
          {[
            {
              id: 'e1',
              title: 'Zone A · Tomato',
              sub: 'Flowering stage · 2 acres',
              badge: 'Healthy',
              icon: theme.icons.crops.tomato,
            },
            {
              id: 'e2',
              title: 'Zone B · Green Gram',
              sub: 'Vegetative stage · 1.5 acres',
              badge: 'Healthy',
              icon: theme.icons.crops.greenGram,
            },
            {
              id: 'e3',
              title: 'Zone C · Maize',
              sub: 'Vegetative stage · 1 acre',
              badge: 'Optimal',
              icon: theme.icons.crops.maize,
            },
          ].map((plot) => (
            <button
              key={plot.id}
              onClick={() => {
                onSelectPlot(plot.id);
                onNavigate('plot-details');
              }}
              className="card-flat"
              style={{
                padding: '12px 14px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                textAlign: 'left',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div
                  style={{
                    width: 40,
                    height: 40,
                    borderRadius: '12px',
                    backgroundColor: theme.colors.primaryTintSoft,
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                  <img src={plot.icon} alt="" style={{ width: 24, height: 24 }} />
                </div>
                <div>
                  <div style={{ fontSize: '13.5px', fontWeight: 700, color: theme.colors.textPrimary }}>
                    {plot.title}
                  </div>
                  <div style={{ fontSize: '11.5px', color: theme.colors.textMuted, marginTop: '2px' }}>
                    {plot.sub}
                  </div>
                </div>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <span
                  className="pill-badge"
                  style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
                >
                  {plot.badge}
                </span>
                <span style={{ color: theme.colors.textLight }}>›</span>
              </div>
            </button>
          ))}
        </div>
      </div>
    </div>
  );
};
