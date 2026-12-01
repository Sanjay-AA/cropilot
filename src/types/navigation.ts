export type ScreenId =
  | 'home'
  | 'notifications'
  | 'climate-shield'
  | 'neuro-irrigation'
  | 'crop-doctor'
  | 'farmbrain-welcome'
  | 'farmbrain-chat'
  | 'my-farm'
  | 'farm-registration'
  | 'add-plot'
  | 'plot-details'
  | 'activity-history';

export interface PlotItem {
  id: string;
  code: string;
  name: string;
  crop: string;
  stage: string;
  area: string;
  moisture: number;
  temp: number;
  humidity: number;
  rainfall: string;
  soilTemp: number;
  recommendedIrrigation: string;
  healthStatus: 'Healthy' | 'Needs Water' | 'Attention';
  plantedDate: string;
  soilType: string;
  irrigationType: string;
  cropIcon: string;
}
