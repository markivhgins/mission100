import { Router, Request, Response, NextFunction } from 'express';
import { authenticate } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { happinessAssessmentSchema, wellnessGoalSchema } from '@mission100/validation';
import { WellnessGoal, HappinessIndex, HealthCheckup, FitnessLog } from '../../models';

const router = Router();

// ─── Record Happiness & Symptoms ───
router.post('/happiness', authenticate, validate(happinessAssessmentSchema), async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { mood, energyLevel, sleepHours, sleepQuality, stressLevel, socialInteraction } = req.body;

    const assessment = await HappinessIndex.create({
      user: req.user!.id,
      mood, energyLevel, sleepHours, sleepQuality, stressLevel, socialInteraction,
      date: new Date()
    });

    res.status(201).json({ success: true, data: assessment });
  } catch (error) {
    next(error);
  }
});

// ─── Get Happiness Trends ───
router.get('/happiness/trends', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { days = '30' } = req.query;
    const since = new Date();
    since.setDate(since.getDate() - Number(days));

    const assessments = await HappinessIndex.find({ user: req.user!.id, date: { $gte: since } }).sort({ date: -1 });

    const avgScore = assessments.length > 0
      ? assessments.reduce((sum: number, a: any) => sum + (a.score || 0), 0) / assessments.length
      : 0;

    res.json({ success: true, data: { assessments, avgScore } });
  } catch (error) {
    next(error);
  }
});

// ─── Set Wellness Goal ───
router.post('/goals', authenticate, validate(wellnessGoalSchema), async (req: Request, res: Response, next: NextFunction) => {
  try {
    const goal = await WellnessGoal.create({
      user: req.user!.id,
      ...req.body,
    });
    res.status(201).json({ success: true, data: goal });
  } catch (error) {
    next(error);
  }
});

// ─── Get Wellness Goals ───
router.get('/goals', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const goals = await WellnessGoal.find({ user: req.user!.id }).sort({ createdAt: -1 });
    res.json({ success: true, data: goals });
  } catch (error) {
    next(error);
  }
});

// ─── Book Health Checkup ───
router.post('/checkups', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const focusArea = req.body.focusArea;
    const preferredDate = req.body.preferredDate;
    const symptoms = req.body.symptoms || '';
    const patientName = req.body.patientName;
    const phone = req.body.phone || req.body.patientPhone;
    const dob = req.body.dob || req.body.patientDob || 'Not specified';
    const address = req.body.address || req.body.patientAddress;
    const gender = req.body.gender || 'Not specified';
    const packageId = req.body.packageId || '';
    const price = typeof req.body.price === 'number' ? req.body.price : 0;
    const paymentStatus = req.body.paymentStatus || 'PENDING';
    
    if (!focusArea || !preferredDate || !patientName || !phone || !address) {
      res.status(400).json({ success: false, error: 'Missing required patient details or booking info' });
      return;
    }

    const checkup = await HealthCheckup.create({
      user: req.user!.id,
      patientName,
      phone,
      dob,
      gender,
      address,
      focusArea,
      packageId,
      price,
      paymentStatus,
      preferredDate,
      symptoms,
    });

    res.status(201).json({ success: true, data: checkup, message: 'Checkup booked successfully.' });
  } catch (error) {
    next(error);
  }
});

// ─── Get Health Checkups ───
router.get('/checkups', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const checkups = await HealthCheckup.find({ user: req.user!.id }).sort({ createdAt: -1 });
    res.json({ success: true, data: checkups });
  } catch (error) {
    next(error);
  }
});

// ─── Daily Vitals Logging ───
router.post('/vitals', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user!.id;
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const { steps, waterIntake, heartRate, bloodPressure, caloriesBurned, distance, activeMinutes } = req.body;

    const updateFields: any = { userId, date: today };
    if (steps !== undefined) updateFields.steps = steps;
    if (waterIntake !== undefined) updateFields.waterIntake = waterIntake;
    if (caloriesBurned !== undefined) updateFields.caloriesBurned = caloriesBurned;
    if (distance !== undefined) updateFields.distance = distance;
    if (activeMinutes !== undefined) updateFields.activeMinutes = activeMinutes;
    if (heartRate) updateFields.heartRate = heartRate;
    if (bloodPressure) updateFields.bloodPressure = bloodPressure;

    const log = await FitnessLog.findOneAndUpdate(
      { userId, date: { $gte: today } },
      updateFields,
      { upsert: true, new: true }
    );

    res.status(200).json({ success: true, data: log, message: 'Daily vitals saved successfully.' });
  } catch (error) {
    next(error);
  }
});

// ─── Get Daily Vitals ───
router.get('/vitals', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user!.id;
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    let log = await FitnessLog.findOne({ userId, date: { $gte: today } });
    if (!log) {
      log = await FitnessLog.create({
        userId,
        date: today,
        steps: 0,
        distance: 0,
        caloriesBurned: 0,
        activeMinutes: 0,
        waterIntake: 0,
      });
    }

    res.json({ success: true, data: log });
  } catch (error) {
    next(error);
  }
});

export default router;
