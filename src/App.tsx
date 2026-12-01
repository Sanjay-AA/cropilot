import { useState } from 'react';
import type { ScreenId } from './types/navigation';
import { BottomNav } from './components/BottomNav';
import { FloatingAiFab } from './components/FloatingAiFab';
import { HomeScreen } from './screens/HomeScreen';
import { NotificationsScreen } from './screens/NotificationsScreen';
import { ClimateShieldScreen } from './screens/ClimateShieldScreen';
import { NeuroIrrigationScreen } from './screens/NeuroIrrigationScreen';
import { CropDoctorScreen } from './screens/CropDoctorScreen';
import { FarmBrainWelcomeScreen } from './screens/FarmBrainWelcomeScreen';
import { FarmBrainChatScreen } from './screens/FarmBrainChatScreen';
import { MyFarmOverviewScreen } from './screens/MyFarmOverviewScreen';
import { FarmRegistrationScreen } from './screens/FarmRegistrationScreen';
import { AddPlotScreen } from './screens/AddPlotScreen';
import { PlotDetailsScreen } from './screens/PlotDetailsScreen';
import { ActivityHistoryScreen } from './screens/ActivityHistoryScreen';

export function App() {
  const [history, setHistory] = useState<ScreenId[]>(['home']);
  const [chatPrompt, setChatPrompt] = useState<string | undefined>(undefined);
  const [, setSelectedPlotId] = useState<string>('e1');

  const currentScreen = history[history.length - 1];

  const navigate = (screen: ScreenId) => {
    setHistory((prev) => (prev[prev.length - 1] === screen ? prev : [...prev, screen]));
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const goBack = () => {
    setHistory((prev) => (prev.length > 1 ? prev.slice(0, -1) : ['home']));
  };

  const handleStartChat = (initialPrompt?: string) => {
    setChatPrompt(initialPrompt);
    navigate('farmbrain-chat');
  };

  const showFab = !['farmbrain-welcome', 'farmbrain-chat', 'farm-registration', 'add-plot'].includes(
    currentScreen
  );

  const renderScreen = () => {
    switch (currentScreen) {
      case 'home':
        return <HomeScreen onNavigate={navigate} />;
      case 'notifications':
        return <NotificationsScreen onBack={goBack} />;
      case 'climate-shield':
        return <ClimateShieldScreen onNavigate={navigate} />;
      case 'neuro-irrigation':
        return <NeuroIrrigationScreen onNavigate={navigate} />;
      case 'crop-doctor':
        return <CropDoctorScreen />;
      case 'farmbrain-welcome':
        return <FarmBrainWelcomeScreen onStartChat={handleStartChat} />;
      case 'farmbrain-chat':
        return <FarmBrainChatScreen initialPrompt={chatPrompt} onBack={goBack} />;
      case 'my-farm':
        return <MyFarmOverviewScreen onNavigate={navigate} onSelectPlot={setSelectedPlotId} />;
      case 'farm-registration':
        return <FarmRegistrationScreen onBack={goBack} onNavigate={navigate} />;
      case 'add-plot':
        return <AddPlotScreen onBack={goBack} onComplete={() => navigate('my-farm')} />;
      case 'plot-details':
        return <PlotDetailsScreen onBack={goBack} onNavigate={navigate} />;
      case 'activity-history':
        return (
          <ActivityHistoryScreen
            onBack={goBack}
            onOpenPlotDetails={() => navigate('plot-details')}
          />
        );
      default:
        return <HomeScreen onNavigate={navigate} />;
    }
  };

  return (
    <div className="app-shell">
      <main className="app-scroll">{renderScreen()}</main>
      {showFab && <FloatingAiFab onClick={() => navigate('farmbrain-welcome')} />}
      <BottomNav activeScreen={currentScreen} onNavigate={navigate} />
    </div>
  );
}

export default App;
