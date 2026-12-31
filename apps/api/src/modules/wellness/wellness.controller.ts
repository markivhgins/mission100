// ═══════════════════════════════════════════════════
// Mission100 — Wellness Controller (Real MongoDB Models)
// ═══════════════════════════════════════════════════

import { Request, Response } from 'express';
import { FitnessLog } from '../../models/FitnessLog';
import { User } from '../../models/User';
import { DietPlan } from '../../models/DietPlan';
import { HappinessIndex } from '../../models/HappinessIndex';
import { AyurvedaProfile } from '../../models/AyurvedaProfile';
import { LongevityProfile } from '../../models/LongevityProfile';

const CHALLENGE_CATALOG = [
  {
    id: 'daily-6k-walk',
    title: 'Daily 6,000 Steps',
    subtitle: 'Build a steady daily walking habit',
    period: 'DAILY',
    metric: 'STEPS',
    target: 6000,
    unit: 'steps',
    points: 50,
    badge: 'Daily Walker',
  },
  {
    id: 'daily-30m-active',
    title: '30 Active Minutes Today',
    subtitle: 'Walk, run, cycle, or stretch for 30 mins',
    period: 'DAILY',
    metric: 'ACTIVE_MINUTES',
    target: 30,
    unit: 'mins',
    points: 40,
    badge: 'Active Mover',
  },
  {
    id: 'weekly-35km-stride',
    title: 'Weekly 35 km Stride',
    subtitle: 'Cover 35 km across walking or running this week',
    period: 'WEEKLY',
    metric: 'DISTANCE',
    target: 35,
    unit: 'km',
    points: 200,
    badge: 'Stride Finisher',
  },
  {
    id: 'weekly-50k-steps',
    title: '50,000 Steps Week',
    subtitle: 'Stay consistent across 7 days',
    period: 'WEEKLY',
    metric: 'STEPS',
    target: 50000,
    unit: 'steps',
    points: 250,
    badge: 'Weekly Champion',
  },
  {
    id: 'monthly-200k-mission',
    title: 'Mission100 200K Club',
    subtitle: 'Reach 200,000 steps this month for longevity',
    period: 'MONTHLY',
    metric: 'STEPS',
    target: 200000,
    unit: 'steps',
    points: 800,
    badge: '200K Longevity Legend',
  },
  {
    id: 'monthly-12-workouts',
    title: '12 Strength & Mobility Sessions',
    subtitle: 'Complete 12 gym, yoga, or home workouts this month',
    period: 'MONTHLY',
    metric: 'SESSIONS',
    target: 12,
    unit: 'sessions',
    points: 600,
    badge: 'Strength Builder',
  },
];

export class WellnessController {

  // ─── Fitness ───

  static async getFitnessData(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      const user = await User.findById(userId).select('fitnessSettings profile').lean();
      const settings = (user as any)?.fitnessSettings || {};
      const stepGoal = settings.dailyStepGoal || 8000;
      const distanceGoal = settings.dailyDistanceGoalKm || 6;
      const activeMinutesGoal = settings.dailyActiveMinutesGoal || 45;

      let log = await FitnessLog.findOne({ userId, date: { $gte: today } });

      if (!log) {
        log = await FitnessLog.create({
          userId,
          date: today,
          steps: 0,
          sensorSteps: 0,
          manualSteps: 0,
          distance: 0,
          caloriesBurned: 0,
          activeMinutes: 0,
          exercises: [],
          sessions: [],
        });
      }

      // Get 30-day history (covers both weekly & monthly views and streaks)
      const monthAgo = new Date(today);
      monthAgo.setDate(monthAgo.getDate() - 29);
      const monthlyLogs = await FitnessLog.find({
        userId,
        date: { $gte: monthAgo },
      }).sort({ date: 1 }).lean();

      const logByDayKey = new Map<string, any>();
      for (const l of monthlyLogs) {
        const d = new Date(l.date);
        d.setHours(0, 0, 0, 0);
        logByDayKey.set(d.toISOString().slice(0, 10), l);
      }

      const monthly: any[] = [];
      for (let i = 29; i >= 0; i--) {
        const d = new Date(today);
        d.setDate(d.getDate() - i);
        const key = d.toISOString().slice(0, 10);
        const entry = logByDayKey.get(key);
        monthly.push({
          date: key,
          day: d.toLocaleDateString('en-US', { weekday: 'short' }),
          dayNum: d.getDate(),
          steps: entry?.steps || 0,
          sensorSteps: entry?.sensorSteps || 0,
          manualSteps: entry?.manualSteps || 0,
          calories: entry?.caloriesBurned || 0,
          distance: entry?.distance || 0,
          activeMinutes: entry?.activeMinutes || 0,
          sessionsCount: (entry?.sessions?.length || 0) + (entry?.exercises?.length || 0),
        });
      }

      const weekly = monthly.slice(-7);

      // Compute walking streak (consecutive days hitting stepGoal ending today or yesterday)
      let currentStreak = 0;
      for (let i = monthly.length - 1; i >= 0; i--) {
        if (monthly[i].steps >= stepGoal) {
          currentStreak++;
        } else if (i === monthly.length - 1) {
          // Today hasn't reached goal yet — check if yesterday started a streak
          continue;
        } else {
          break;
        }
      }

      let longestStreak = 0;
      let runStreak = 0;
      let goalHitDays = 0;
      let totalMonthlySteps = 0;
      for (const m of monthly) {
        totalMonthlySteps += m.steps || 0;
        if ((m.steps || 0) >= stepGoal) {
          goalHitDays++;
          runStreak++;
          if (runStreak > longestStreak) longestStreak = runStreak;
        } else {
          runStreak = 0;
        }
      }

      const milestones = [
        {
          id: 'first-1k',
          title: 'First 1,000 Steps',
          description: 'Start moving with 1,000 steps in a day',
          target: 1000,
          current: Math.min(log.steps || 0, 1000),
          unlocked: (log.steps || 0) >= 1000 || totalMonthlySteps >= 1000,
          icon: 'footprints',
        },
        {
          id: 'goal-crusher',
          title: 'Daily Goal Achiever',
          description: `Hit your ${stepGoal.toLocaleString()} daily step goal`,
          target: stepGoal,
          current: Math.min(log.steps || 0, stepGoal),
          unlocked: goalHitDays >= 1 || (log.steps || 0) >= stepGoal,
          icon: 'target',
        },
        {
          id: 'streak-3',
          title: '3-Day Walking Streak',
          description: 'Hit your daily step goal 3 days in a row',
          target: 3,
          current: Math.min(longestStreak, 3),
          unlocked: longestStreak >= 3,
          icon: 'fire',
        },
        {
          id: 'streak-7',
          title: '7-Day Consistency',
          description: 'A full week of meeting your walking goal',
          target: 7,
          current: Math.min(longestStreak, 7),
          unlocked: longestStreak >= 7,
          icon: 'trophy',
        },
        {
          id: 'monthly-100k',
          title: '100K Monthly Steps',
          description: 'Accumulate 100,000 steps over 30 days',
          target: 100000,
          current: Math.min(totalMonthlySteps, 100000),
          unlocked: totalMonthlySteps >= 100000,
          icon: 'medal',
        },
      ];

      res.json({
        success: true,
        data: {
          today: {
            steps: log.steps || 0,
            sensorSteps: (log as any).sensorSteps || 0,
            manualSteps: (log as any).manualSteps || 0,
            distance: log.distance || 0,
            calories: log.caloriesBurned || 0,
            isCalorieEstimate: true,
            activeMinutes: log.activeMinutes || 0,
            exercises: log.exercises || [],
            sessions: (log as any).sessions || [],
            heartRate: log.heartRate || {},
            bloodPressure: (log as any).bloodPressure || null,
            sleep: log.sleep || {},
            waterIntake: log.waterIntake || 0,
            source: log.source || 'MANUAL',
          },
          weekly,
          monthly,
          targets: {
            steps: stepGoal,
            calories: Math.round(stepGoal * 0.04),
            distance: distanceGoal,
            activeMinutes: activeMinutesGoal,
          },
          streak: {
            current: currentStreak,
            longest: longestStreak,
            goalHitDays,
          },
          milestones,
          leaderboardOptIn: Boolean(settings.leaderboardOptIn),
          leaderboardAlias: settings.leaderboardAlias || (user as any)?.profile?.firstName || 'Walker',
          leaderboardGroup: settings.leaderboardGroup || 'Mission100 Walkers',
        },
        message: 'Fitness data retrieved',
      });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async updateFitnessData(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      const log = await FitnessLog.findOneAndUpdate(
        { userId, date: { $gte: today } },
        { ...req.body, userId, date: today },
        { upsert: true, new: true }
      );

      res.json({ success: true, data: log, message: 'Fitness data updated' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async syncFitnessSteps(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const { syncId, sensorSteps, manualStepsDelta, distanceKm, caloriesEstimated, activeMinutes, source } = req.body;

      const today = new Date();
      today.setHours(0, 0, 0, 0);

      let log = await FitnessLog.findOne({ userId, date: { $gte: today } });
      if (!log) {
        log = await FitnessLog.create({ userId, date: today, steps: 0, sensorSteps: 0, manualSteps: 0 });
      }

      if (syncId && (log as any).processedSyncIds?.includes(syncId)) {
        return res.json({ success: true, data: log, deduplicated: true, message: 'Sync already processed' });
      }

      // Cap unrealistic single-day values for server-side validation
      const safeSensor = typeof sensorSteps === 'number' ? Math.max(0, Math.min(100000, Math.round(sensorSteps))) : ((log as any).sensorSteps || 0);
      const safeManual = ((log as any).manualSteps || 0) + (typeof manualStepsDelta === 'number' ? Math.max(0, Math.min(50000, Math.round(manualStepsDelta))) : 0);
      const totalSteps = Math.max(safeSensor + safeManual, log.steps || 0);

      (log as any).sensorSteps = safeSensor;
      (log as any).manualSteps = safeManual;
      log.steps = totalSteps;
      log.distance = typeof distanceKm === 'number'
        ? Math.max(log.distance || 0, Number(distanceKm.toFixed(2)))
        : Number((totalSteps * 0.00076).toFixed(2));
      log.caloriesBurned = typeof caloriesEstimated === 'number'
        ? Math.max(log.caloriesBurned || 0, Math.round(caloriesEstimated))
        : Math.round(totalSteps * 0.04);
      if (typeof activeMinutes === 'number') {
        log.activeMinutes = Math.max(log.activeMinutes || 0, Math.round(activeMinutes));
      }
      if (source && ['MANUAL', 'APPLE_HEALTH', 'GOOGLE_FIT', 'FITBIT', 'GARMIN'].includes(source)) {
        log.source = source;
      }
      if (syncId) {
        (log as any).processedSyncIds = [...((log as any).processedSyncIds || []).slice(-50), syncId];
      }

      await log.save();
      res.json({ success: true, data: log, message: 'Fitness steps synced' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async logActivitySession(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const {
        syncId,
        mode = 'WALKING',
        title,
        source = 'MANUAL',
        durationMinutes = 0,
        distanceKm = 0,
        steps = 0,
        paceMinPerKm,
        speedKmh,
        caloriesEstimated,
        intensity = 'MODERATE',
        notes,
      } = req.body;

      if (!durationMinutes || durationMinutes <= 0) {
        return res.status(400).json({ success: false, error: 'Duration must be greater than 0 minutes' });
      }

      const today = new Date();
      today.setHours(0, 0, 0, 0);

      let log = await FitnessLog.findOne({ userId, date: { $gte: today } });
      if (!log) {
        log = await FitnessLog.create({ userId, date: today, steps: 0, sensorSteps: 0, manualSteps: 0 });
      }

      if (syncId && (log as any).processedSyncIds?.includes(syncId)) {
        return res.json({ success: true, data: log, deduplicated: true, message: 'Session already logged' });
      }

      const safeCalories = typeof caloriesEstimated === 'number'
        ? Math.round(caloriesEstimated)
        : Math.round(durationMinutes * (mode === 'RUNNING' ? 9.5 : mode === 'CYCLING' ? 7.5 : mode === 'WORKOUT' ? 6.5 : 4.2));

      const sessionObj = {
        syncId,
        mode,
        title: title || `${mode.charAt(0) + mode.slice(1).toLowerCase()} Session`,
        source,
        durationMinutes: Math.round(durationMinutes),
        distanceKm: Number(Number(distanceKm || 0).toFixed(2)),
        steps: Math.round(steps || 0),
        paceMinPerKm: paceMinPerKm ? Number(Number(paceMinPerKm).toFixed(2)) : undefined,
        speedKmh: speedKmh ? Number(Number(speedKmh).toFixed(1)) : undefined,
        caloriesEstimated: safeCalories,
        isCalorieEstimate: true,
        intensity,
        notes,
        recordedAt: new Date(),
      };

      (log as any).sessions = [sessionObj, ...((log as any).sessions || [])];
      log.activeMinutes = (log.activeMinutes || 0) + sessionObj.durationMinutes;
      log.distance = Number(((log.distance || 0) + sessionObj.distanceKm).toFixed(2));
      log.caloriesBurned = (log.caloriesBurned || 0) + safeCalories;

      if (sessionObj.steps > 0) {
        if (source === 'SENSOR') {
          (log as any).sensorSteps = ((log as any).sensorSteps || 0) + sessionObj.steps;
        } else {
          (log as any).manualSteps = ((log as any).manualSteps || 0) + sessionObj.steps;
        }
        log.steps = (log.steps || 0) + sessionObj.steps;
      }

      if (mode === 'WORKOUT') {
        log.exercises.push({
          type: sessionObj.title,
          duration: sessionObj.durationMinutes,
          intensity,
          calories: safeCalories,
          notes,
        });
      }

      if (syncId) {
        (log as any).processedSyncIds = [...((log as any).processedSyncIds || []).slice(-50), syncId];
      }

      await log.save();
      res.status(201).json({ success: true, data: { session: sessionObj, log }, message: 'Activity session logged' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async updateFitnessGoals(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const { dailyStepGoal, dailyDistanceGoalKm, dailyActiveMinutesGoal } = req.body;

      const update: any = {};
      if (typeof dailyStepGoal === 'number') {
        update['fitnessSettings.dailyStepGoal'] = Math.max(1000, Math.min(50000, Math.round(dailyStepGoal)));
      }
      if (typeof dailyDistanceGoalKm === 'number') {
        update['fitnessSettings.dailyDistanceGoalKm'] = Math.max(1, Math.min(100, Number(dailyDistanceGoalKm)));
      }
      if (typeof dailyActiveMinutesGoal === 'number') {
        update['fitnessSettings.dailyActiveMinutesGoal'] = Math.max(10, Math.min(300, Math.round(dailyActiveMinutesGoal)));
      }

      const user = await User.findByIdAndUpdate(userId, { $set: update }, { new: true }).select('fitnessSettings').lean();
      res.json({ success: true, data: (user as any)?.fitnessSettings || {}, message: 'Fitness goals updated' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async getChallenges(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const today = new Date();
      today.setHours(0, 0, 0, 0);
      const weekAgo = new Date(today);
      weekAgo.setDate(weekAgo.getDate() - 6);
      const monthAgo = new Date(today);
      monthAgo.setDate(monthAgo.getDate() - 29);

      const [user, monthLogs] = await Promise.all([
        User.findById(userId).select('fitnessSettings').lean(),
        FitnessLog.find({ userId, date: { $gte: monthAgo } }).lean(),
      ]);

      const joinedIds: string[] = (user as any)?.fitnessSettings?.joinedChallenges || [];
      const todayLog = monthLogs.find((l: any) => new Date(l.date) >= today) as any;
      const weekLogs = monthLogs.filter((l: any) => new Date(l.date) >= weekAgo);

      const challenges = CHALLENGE_CATALOG.map((c) => {
        let current = 0;
        if (c.period === 'DAILY') {
          if (c.metric === 'STEPS') current = todayLog?.steps || 0;
          if (c.metric === 'ACTIVE_MINUTES') current = todayLog?.activeMinutes || 0;
        } else if (c.period === 'WEEKLY') {
          if (c.metric === 'STEPS') current = weekLogs.reduce((s, l: any) => s + (l.steps || 0), 0);
          if (c.metric === 'DISTANCE') current = Number(weekLogs.reduce((s, l: any) => s + (l.distance || 0), 0).toFixed(1));
        } else if (c.period === 'MONTHLY') {
          if (c.metric === 'STEPS') current = monthLogs.reduce((s, l: any) => s + (l.steps || 0), 0);
          if (c.metric === 'SESSIONS') {
            current = monthLogs.reduce((s, l: any) => s + (l.sessions?.length || 0) + (l.exercises?.length || 0), 0);
          }
        }
        const joined = joinedIds.includes(c.id);
        return {
          ...c,
          joined,
          current,
          progress: Math.min(1, Number((current / c.target).toFixed(3))),
          completed: current >= c.target,
        };
      });

      res.json({ success: true, data: challenges });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async toggleChallenge(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const { id } = req.params;
      const exists = CHALLENGE_CATALOG.some((c) => c.id === id);
      if (!exists) {
        return res.status(404).json({ success: false, error: 'Challenge not found' });
      }

      const user = await User.findById(userId);
      if (!user) return res.status(404).json({ success: false, error: 'User not found' });

      const currentJoined: string[] = (user as any).fitnessSettings?.joinedChallenges || [];
      const isJoined = currentJoined.includes(id);
      const updated = isJoined ? currentJoined.filter((x) => x !== id) : [...currentJoined, id];

      await User.findByIdAndUpdate(userId, { $set: { 'fitnessSettings.joinedChallenges': updated } });
      res.json({ success: true, data: { id, joined: !isJoined, joinedChallenges: updated } });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async getLeaderboard(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const scope = (req.query.scope as string) || 'all';
      const period = (req.query.period as string) || 'week'; // today | week | month

      const startDate = new Date();
      startDate.setHours(0, 0, 0, 0);
      if (period === 'week') {
        startDate.setDate(startDate.getDate() - 6);
      } else if (period === 'month') {
        startDate.setDate(startDate.getDate() - 29);
      }

      const currentUser = await User.findById(userId).select('fitnessSettings profile').lean();
      const optIn = (currentUser as any)?.fitnessSettings?.leaderboardOptIn !== false;
      const myGroup = (currentUser as any)?.fitnessSettings?.leaderboardGroup || 'Mission100 Walkers';

      // Fetch active community participants (privacy-safe: only alias/firstName & group, never email/phone/medical data)
      const participants = await User.find({ isActive: true, role: 'PATIENT' })
        .select('_id profile.firstName fitnessSettings.leaderboardAlias fitnessSettings.leaderboardGroup fitnessSettings.leaderboardOptIn')
        .limit(100)
        .lean();

      const userIds = participants.map((u: any) => u._id);
      const logs = await FitnessLog.find({ userId: { $in: userIds }, date: { $gte: startDate } }).lean();

      const stepsByUser = new Map<string, number>();
      const distanceByUser = new Map<string, number>();
      for (const l of logs) {
        const uid = String((l as any).userId);
        stepsByUser.set(uid, (stepsByUser.get(uid) || 0) + ((l as any).steps || 0));
        distanceByUser.set(uid, Number(((distanceByUser.get(uid) || 0) + ((l as any).distance || 0)).toFixed(2)));
      }

      if (scope === 'groups') {
        const groupMap = new Map<string, { group: string; members: number; totalSteps: number }>();
        for (const u of participants) {
          const gName = (u as any).fitnessSettings?.leaderboardGroup || 'Mission100 Walkers';
          const cur = groupMap.get(gName) || { group: gName, members: 0, totalSteps: 0 };
          cur.members += 1;
          cur.totalSteps += stepsByUser.get(String(u._id)) || 0;
          groupMap.set(gName, cur);
        }
        const groups = Array.from(groupMap.values())
          .sort((a, b) => b.totalSteps - a.totalSteps)
          .map((g, idx) => ({ rank: idx + 1, ...g }));

        return res.json({
          success: true,
          data: {
            optIn,
            scope,
            period,
            myRank: groups.findIndex((g) => g.group === myGroup) + 1 || null,
            mySteps: stepsByUser.get(String(userId)) || 0,
            totalParticipants: groups.length,
            entries: groups,
          },
        });
      }

      let filteredUsers = participants;
      if (scope === 'friends') {
        filteredUsers = participants.filter(
          (u: any) => (u.fitnessSettings?.leaderboardGroup || 'Mission100 Walkers') === myGroup
        );
      }

      const entries = filteredUsers
        .map((u: any) => {
          const uid = String(u._id);
          return {
            userId: uid,
            name: u.fitnessSettings?.leaderboardAlias || u.profile?.firstName || 'Walker',
            group: u.fitnessSettings?.leaderboardGroup || 'Mission100 Walkers',
            weeklySteps: stepsByUser.get(uid) || 0,
            distanceKm: distanceByUser.get(uid) || 0,
            isCurrentUser: uid === String(userId),
          };
        })
        .sort((a, b) => b.weeklySteps - a.weeklySteps)
        .map((e, idx) => ({ rank: idx + 1, ...e }));

      const me = entries.find((e) => e.isCurrentUser);

      res.json({
        success: true,
        data: {
          optIn,
          scope,
          period,
          myRank: me?.rank || null,
          mySteps: me?.weeklySteps || 0,
          totalParticipants: entries.length,
          entries,
        },
      });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async updateLeaderboardOptIn(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const { optIn, alias, group } = req.body;

      const update: any = { 'fitnessSettings.leaderboardOptIn': Boolean(optIn) };
      if (typeof alias === 'string' && alias.trim().length > 0) {
        update['fitnessSettings.leaderboardAlias'] = alias.trim().slice(0, 40);
      }
      if (typeof group === 'string' && group.trim().length > 0) {
        update['fitnessSettings.leaderboardGroup'] = group.trim().slice(0, 50);
      }

      const user = await User.findByIdAndUpdate(userId, { $set: update }, { new: true }).select('fitnessSettings').lean();
      res.json({ success: true, data: (user as any)?.fitnessSettings || {}, message: 'Leaderboard preference saved' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  // ─── Diet ───

  static async getDietPlan(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const plan = await DietPlan.findOne({ userId, endDate: { $gte: new Date() } })
        .sort({ startDate: -1 }).lean();

      if (!plan) {
        // Return default AI-generated plan template
        return res.json({
          success: true,
          data: {
            title: 'Balanced Wellness Plan',
            goal: 'MAINTENANCE',
            dailyTargets: {
              calories: 2000,
              protein: 75,
              carbs: 250,
              fats: 65,
              fiber: 30,
              water: 2.5,
            },
            meals: [
              {
                type: 'BREAKFAST',
                time: '08:00',
                items: [
                  { name: 'Oatmeal with fruits', quantity: '1 bowl', calories: 350, protein: 12, carbs: 60, fats: 8 },
                  { name: 'Green tea', quantity: '1 cup', calories: 5, protein: 0, carbs: 1, fats: 0 },
                ],
                totalCalories: 355,
              },
              {
                type: 'LUNCH',
                time: '12:30',
                items: [
                  { name: 'Brown rice with dal', quantity: '1 plate', calories: 450, protein: 18, carbs: 70, fats: 10 },
                  { name: 'Mixed vegetable curry', quantity: '1 bowl', calories: 150, protein: 5, carbs: 15, fats: 8 },
                  { name: 'Cucumber salad', quantity: '1 bowl', calories: 50, protein: 2, carbs: 8, fats: 1 },
                ],
                totalCalories: 650,
              },
              {
                type: 'DINNER',
                time: '19:00',
                items: [
                  { name: 'Grilled chicken breast', quantity: '200g', calories: 330, protein: 60, carbs: 0, fats: 8 },
                  { name: 'Steamed vegetables', quantity: '1 bowl', calories: 100, protein: 4, carbs: 12, fats: 2 },
                  { name: 'Roti', quantity: '2 pieces', calories: 200, protein: 6, carbs: 40, fats: 2 },
                ],
                totalCalories: 630,
              },
              {
                type: 'SNACK_1',
                time: '16:00',
                items: [
                  { name: 'Mixed nuts', quantity: '30g', calories: 180, protein: 5, carbs: 6, fats: 16 },
                  { name: 'Coconut water', quantity: '1 glass', calories: 45, protein: 1, carbs: 10, fats: 0 },
                ],
                totalCalories: 225,
              },
            ],
            totalDailyCalories: 1860,
          },
          message: 'Diet plan retrieved',
        });
      }

      res.json({ success: true, data: plan, message: 'Diet plan retrieved' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async createDietPlan(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const plan = await DietPlan.create({ ...req.body, userId });
      res.status(201).json({ success: true, data: plan, message: 'Diet plan created' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  // ─── Happiness ───

  static async getHappinessIndex(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const days = parseInt(req.query.days as string) || 30;

      const cutoff = new Date();
      cutoff.setDate(cutoff.getDate() - days);

      const entries = await HappinessIndex.find({ userId, date: { $gte: cutoff } })
        .sort({ date: -1 }).lean();

      const latest = entries[0] || null;

      res.json({
        success: true,
        data: {
          latest,
          history: entries.map(e => ({
            date: e.date,
            score: e.happinessScore,
            mood: e.mood,
            stressLevel: e.stressLevel,
            energyLevel: e.energyLevel,
            sleepQuality: e.sleepQuality,
          })),
          average: entries.length
            ? Math.round(entries.reduce((s, e) => s + e.happinessScore, 0) / entries.length)
            : 0,
          trend: latest?.trend || 'STABLE',
        },
        message: 'Happiness index retrieved',
      });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async submitHappiness(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      const { mood, energyLevel, sleepHours, sleepQuality, stressLevel, socialInteraction, gratitudeNotes } = req.body;

      // Calculate happiness score (0-100)
      const moodScore = ((mood || 3) / 5) * 25;
      const energyScore = ((energyLevel || 5) / 10) * 20;
      const sleepScore = ((sleepQuality || 5) / 10) * 20;
      const stressInverse = (1 - (stressLevel || 5) / 10) * 20;
      const socialScore = ((socialInteraction || 5) / 10) * 15;
      const happinessScore = Math.round(moodScore + energyScore + sleepScore + stressInverse + socialScore);

      // Get previous score for trend
      const previous = await HappinessIndex.findOne({ userId }).sort({ date: -1 }).lean();
      let trend = 'STABLE';
      if (previous) {
        if (happinessScore > previous.happinessScore + 5) trend = 'IMPROVING';
        else if (happinessScore < previous.happinessScore - 5) trend = 'DECLINING';
      }

      const entry = await HappinessIndex.create({
        userId,
        date: new Date(),
        mood, energyLevel, sleepHours, sleepQuality, stressLevel,
        socialInteraction, gratitudeNotes, happinessScore,
        previousScore: previous?.happinessScore || null,
        trend,
      });

      res.status(201).json({ success: true, data: entry, message: 'Happiness logged' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  // ─── Ayurveda ───

  static async getAyurvedaProfile(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      let profile = await AyurvedaProfile.findOne({ userId }).lean();

      if (!profile) {
        // Default profile
        return res.json({
          success: true,
          data: {
            primaryDosha: 'PITTA',
            doshaScores: { vata: 25, pitta: 45, kapha: 30 },
            recommendations: {
              diet: [
                'Favor cool, refreshing foods',
                'Include sweet, bitter, and astringent tastes',
                'Reduce spicy, sour, and salty foods',
                'Eat fresh fruits and vegetables',
              ],
              lifestyle: [
                'Practice cooling pranayama (Sheetali)',
                'Avoid excessive heat and sun exposure',
                'Maintain a regular daily routine',
                'Take breaks during intense work',
              ],
              herbs: ['Amla', 'Shatavari', 'Brahmi', 'Neem'],
              yogaPractices: ['Moon Salutation', 'Forward bends', 'Seated twists', 'Savasana'],
              exerciseTypes: ['Swimming', 'Walking', 'Gentle yoga', 'Cycling'],
              seasonalAdvice: 'During summer, avoid peak sun hours and stay hydrated with coconut water.',
            },
          },
          message: 'Take the dosha quiz to get your personalized Ayurveda profile',
        });
      }

      res.json({ success: true, data: profile, message: 'Ayurveda profile retrieved' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async submitAyurvedaAssessment(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;

      const profile = await AyurvedaProfile.findOneAndUpdate(
        { userId },
        { ...req.body, userId, assessmentDate: new Date() },
        { upsert: true, new: true }
      );

      res.status(201).json({ success: true, data: profile, message: 'Ayurveda profile saved' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  // ─── Longevity ───

  static async getLongevityProfile(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;
      let profile = await LongevityProfile.findOne({ userId }).lean();

      if (!profile) {
        return res.json({
          success: true,
          data: {
            actualAge: 35,
            biologicalAge: 31,
            lifeExpectancy: 87,
            healthspanYears: 78,
            factors: {
              sleep: { score: 75, label: 'Good', recommendation: 'Maintain 7-8 hours' },
              exercise: { score: 70, label: 'Active', recommendation: 'Add strength training 2x/week' },
              nutrition: { score: 80, label: 'Excellent', recommendation: 'Keep balanced diet' },
              stress: { score: 60, label: 'Moderate', recommendation: 'Try daily meditation' },
              socialConnection: { score: 85, label: 'Strong', recommendation: 'Maintain social bonds' },
              cognitiveHealth: { score: 72, label: 'Good', recommendation: 'Learn new skills regularly' },
            },
            recommendations: [
              'Add 30 minutes of strength training twice per week',
              'Practice 10 minutes of daily mindfulness meditation',
              'Include more omega-3 rich foods in your diet',
              'Get regular health screenings annually',
            ],
            bioMarkers: {
              bmi: 23.5,
              bloodPressure: '120/80',
              restingHeartRate: 68,
              hba1c: 5.4,
            },
          },
          message: 'Longevity profile retrieved',
        });
      }

      res.json({ success: true, data: profile, message: 'Longevity profile retrieved' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }

  static async updateLongevityProfile(req: Request, res: Response) {
    try {
      const userId = (req as any).user.id;

      const profile = await LongevityProfile.findOneAndUpdate(
        { userId },
        { ...req.body, userId },
        { upsert: true, new: true }
      );

      res.json({ success: true, data: profile, message: 'Longevity profile updated' });
    } catch (error: any) {
      res.status(500).json({ success: false, error: error.message });
    }
  }
}
