import { Router } from 'express';
import { WellnessController } from './wellness.controller';
import { authenticate } from '../../middleware/auth';

const router = Router();

// Fitness
router.get('/fitness', authenticate, WellnessController.getFitnessData);
router.put('/fitness', authenticate, WellnessController.updateFitnessData);
router.post('/fitness/sync', authenticate, WellnessController.syncFitnessSteps);
router.post('/fitness/sessions', authenticate, WellnessController.logActivitySession);
router.put('/fitness/goals', authenticate, WellnessController.updateFitnessGoals);

// Challenges & Opt-In Leaderboards
router.get('/challenges', authenticate, WellnessController.getChallenges);
router.post('/challenges/:id/toggle', authenticate, WellnessController.toggleChallenge);
router.get('/leaderboard', authenticate, WellnessController.getLeaderboard);
router.put('/leaderboard/opt-in', authenticate, WellnessController.updateLeaderboardOptIn);

// Diet
router.get('/diet', authenticate, WellnessController.getDietPlan);
router.post('/diet', authenticate, WellnessController.createDietPlan);

// Happiness
router.get('/happiness', authenticate, WellnessController.getHappinessIndex);
router.post('/happiness', authenticate, WellnessController.submitHappiness);

// Ayurveda
router.get('/ayurveda', authenticate, WellnessController.getAyurvedaProfile);
router.post('/ayurveda', authenticate, WellnessController.submitAyurvedaAssessment);

// Longevity
router.get('/longevity', authenticate, WellnessController.getLongevityProfile);
router.put('/longevity', authenticate, WellnessController.updateLongevityProfile);

export default router;
