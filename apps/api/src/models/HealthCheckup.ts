import { Schema, model } from 'mongoose';

const HealthCheckupSchema = new Schema({
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    patientName: { type: String, required: true },
    phone: { type: String, required: true },
    dob: { type: String, default: 'Not specified' },
    gender: { type: String, default: 'Not specified' },
    address: { type: String, required: true },
    focusArea: { type: String, required: true },
    packageId: { type: String },
    price: { type: Number, default: 0 },
    paymentStatus: {
        type: String,
        enum: ['FREE', 'PENDING', 'PAID', 'FAILED'],
        default: 'FREE'
    },
    razorpayOrderId: { type: String },
    razorpayPaymentId: { type: String },
    preferredDate: { type: String, required: true },
    symptoms: { type: String },
    status: {
        type: String,
        enum: ['PENDING', 'SAMPLE_COLLECTED', 'REVIEWED', 'COMPLETED', 'CANCELLED'],
        default: 'PENDING'
    },
    assignedDoctor: { type: Schema.Types.ObjectId, ref: 'Doctor' },
    reportRecordId: { type: Schema.Types.ObjectId, ref: 'MedicalRecord' },
    completedAt: { type: Date }
}, {
    timestamps: true,
    collection: 'health_checkups'
});

HealthCheckupSchema.index({ user: 1, createdAt: -1 });
HealthCheckupSchema.index({ status: 1, createdAt: -1 });

export const HealthCheckup = model('HealthCheckup', HealthCheckupSchema);
