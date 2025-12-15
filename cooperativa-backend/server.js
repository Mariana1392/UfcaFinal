const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

const app = express();
app.use(cors());
app.use(express.json());

const JWT_SECRET = 'tu_clave_secreta_super_segura_12345';
const MONGODB_URI = "mongodb+srv://Dairo-Montiel:dairo511@dairo.adhx4ax.mongodb.net/cooperativa_2?retryWrites=true&w=majority";
// Conexión a MongoDB
mongoose.connect(MONGODB_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true
}).then(() => console.log('MongoDB conectado'))
  .catch(err => console.log('Error MongoDB:', err));

// ==================== SCHEMAS ====================

const RoleSchema = new mongoose.Schema({
  name: { type: String, required: true, unique: true },
  description: String,
  permissions: [{ type: String }],
  createdAt: { type: Date, default: Date.now }
});

const UserSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  firstName: { type: String, required: true },
  lastName: { type: String, required: true },
  phone: String,
  role: { type: mongoose.Schema.Types.ObjectId, ref: 'Role' },
  isActive: { type: Boolean, default: true },
  createdAt: { type: Date, default: Date.now }
});

const AssociateSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  associateNumber: { type: String, unique: true },
  identification: { type: String, required: true },
  address: String,
  city: String,
  joinDate: { type: Date, default: Date.now },
  status: { type: String, default: 'active' }
});

const SavingSchema = new mongoose.Schema({
  associateId: { type: mongoose.Schema.Types.ObjectId, ref: 'Associate' },
  amount: { type: Number, required: true },
  type: { type: String, default: 'permanent' },
  description: String,
  date: { type: Date, default: Date.now },
  balance: { type: Number, default: 0 }
});

const CreditSchema = new mongoose.Schema({
  associateId: { type: mongoose.Schema.Types.ObjectId, ref: 'Associate' },
  amount: { type: Number, required: true },
  interestRate: { type: Number, required: true },
  term: { type: Number, required: true },
  monthlyPayment: Number,
  balance: Number,
  status: { type: String, default: 'active' },
  approvalDate: Date,
  createdAt: { type: Date, default: Date.now }
});

const ReferralSchema = new mongoose.Schema({
  referrerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Associate' },
  referredId: { type: mongoose.Schema.Types.ObjectId, ref: 'Associate' },
  date: { type: Date, default: Date.now },
  status: { type: String, default: 'active' },
  bonus: Number
});

const SaleSchema = new mongoose.Schema({
  associateId: { type: mongoose.Schema.Types.ObjectId, ref: 'Associate' },
  products: [{
    name: String,
    quantity: Number,
    price: Number
  }],
  total: { type: Number, required: true },
  date: { type: Date, default: Date.now },
  status: { type: String, default: 'completed' },
  paymentMethod: String
});

const DashboardMetricSchema = new mongoose.Schema({
  metric: String,
  value: Number,
  date: { type: Date, default: Date.now },
  category: String
});

// ==================== MODELS ====================
const Role = mongoose.model('Role', RoleSchema);
const User = mongoose.model('User', UserSchema);
const Associate = mongoose.model('Associate', AssociateSchema);
const Saving = mongoose.model('Saving', SavingSchema);
const Credit = mongoose.model('Credit', CreditSchema);
const Referral = mongoose.model('Referral', ReferralSchema);
const Sale = mongoose.model('Sale', SaleSchema);
const DashboardMetric = mongoose.model('DashboardMetric', DashboardMetricSchema);

// ==================== MIDDLEWARE ====================

const authMiddleware = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) return res.status(401).json({ message: 'Token no proporcionado' });
    
    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await User.findById(decoded.id).populate('role');
    if (!user) return res.status(401).json({ message: 'Usuario no encontrado' });
    
    req.userId = decoded.id;
    req.user = user;
    next();
  } catch (error) {
    res.status(401).json({ message: 'Token inválido' });
  }
};

const isAdmin = (req, res, next) => {
  if (!req.user || !req.user.role || req.user.role.name !== 'administrador') {
    return res.status(403).json({ message: 'Acceso denegado: se requieren permisos de administrador' });
  }
  next();
};

const checkPermission = (permission) => {
  return (req, res, next) => {
    if (!req.user || !req.user.role) {
      return res.status(403).json({ message: 'Acceso denegado' });
    }
    const userPermissions = req.user.role.permissions || [];
    if (userPermissions.includes('all') || userPermissions.includes(permission)) {
      return next();
    }
    res.status(403).json({ message: `Acceso denegado: se requiere el permiso '${permission}'` });
  };
};

// ==================== RUTAS DE AUTENTICACIÓN ====================


app.post('/api/auth/register', async (req, res) => {
  try {
    const { email, password, firstName, lastName, phone } = req.body;
    
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(400).json({ message: 'El email ya está registrado' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
 
    const asociadoRole = await Role.findOne({ name: 'asociado' });
    
    const user = new User({
      email,
      password: hashedPassword,
      firstName,
      lastName,
      phone,
      role: asociadoRole?._id
    });

    await user.save();
    
    // Crea automáticamente registro de asociado
    const lastAssociate = await Associate.findOne().sort({ associateNumber: -1 });
    let nextNumber = 1;
    if (lastAssociate && lastAssociate.associateNumber) {
      const lastNum = parseInt(lastAssociate.associateNumber.replace('A', ''));
      nextNumber = lastNum + 1;
    }
    const associateNumber = `A${String(nextNumber).padStart(3, '0')}`;
    
    const newAssociate = new Associate({
      userId: user._id,
      associateNumber: associateNumber,
      identification: `ID-${user._id.toString().slice(-8)}`,
      address: '',
      city: '',
      joinDate: new Date(),
      status: 'active'
    });
    
    await newAssociate.save();
    
    res.status(201).json({ 
      message: 'Usuario registrado exitosamente', 
      userId: user._id,
      associateNumber: associateNumber
    });
  } catch (error) {
    res.status(500).json({ message: 'Error al registrar usuario', error: error.message });
  }
});

// Login
app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    
    const user = await User.findOne({ email }).populate('role');
    if (!user) {
      return res.status(401).json({ message: 'Credenciales inválidas' });
    }

    const isValidPassword = await bcrypt.compare(password, user.password);
    if (!isValidPassword) {
      return res.status(401).json({ message: 'Credenciales inválidas' });
    }

    const token = jwt.sign({ id: user._id }, JWT_SECRET, { expiresIn: '24h' });
    
    res.json({
      token,
      user: {
        id: user._id,
        email: user.email,
        firstName: user.firstName,
        lastName: user.lastName,
        role: user.role
      }
    });
  } catch (error) {
    res.status(500).json({ message: 'Error al iniciar sesión', error: error.message });
  }
});

// ==================== RUTAS DE ROLES (Solo Admin) ====================

app.get('/api/roles', authMiddleware, isAdmin, async (req, res) => {
  try {
    const roles = await Role.find();
    res.json(roles);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener roles', error: error.message });
  }
});

app.get('/api/roles/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const role = await Role.findById(req.params.id);
    if (!role) return res.status(404).json({ message: 'Rol no encontrado' });
    res.json(role);
  } catch (error) {
    res.status(500).json({ message: 'Error al buscar rol', error: error.message });
  }
});

app.get('/api/roles/:id/permissions', authMiddleware, isAdmin, async (req, res) => {
  try {
    const role = await Role.findById(req.params.id);
    if (!role) return res.status(404).json({ message: 'Rol no encontrado' });
    res.json({ permissions: role.permissions });
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener permisos', error: error.message });
  }
});

// ==================== RUTAS DE USUARIOS ====================

// Listar usuarios (solo admin)
app.get('/api/users', authMiddleware, isAdmin, async (req, res) => {
  try {
    const users = await User.find().select('-password').populate('role');
    res.json(users);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener usuarios', error: error.message });
  }
});

// Buscar usuario (solo admin)
app.get('/api/users/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const user = await User.findById(req.params.id).select('-password').populate('role');
    if (!user) return res.status(404).json({ message: 'Usuario no encontrado' });
    res.json(user);
  } catch (error) {
    res.status(500).json({ message: 'Error al buscar usuario', error: error.message });
  }
});


app.put('/api/users/:id/role', authMiddleware, isAdmin, async (req, res) => {
  try {
    const { roleId } = req.body;
    const user = await User.findByIdAndUpdate(
      req.params.id,
      { role: roleId },
      { new: true }
    ).populate('role');
    
    if (!user) return res.status(404).json({ message: 'Usuario no encontrado' });
    

    if (user.role.name === 'asociado') {
      // Verificar si ya existe un asociado para este usuario
      const existingAssociate = await Associate.findOne({ userId: user._id });
      
      if (!existingAssociate) {

        const lastAssociate = await Associate.findOne().sort({ associateNumber: -1 });
        let nextNumber = 1;
        if (lastAssociate && lastAssociate.associateNumber) {
          const lastNum = parseInt(lastAssociate.associateNumber.replace('A', ''));
          nextNumber = lastNum + 1;
        }
        const associateNumber = `A${String(nextNumber).padStart(3, '0')}`;
        
        // Crear asociado
        const newAssociate = new Associate({
          userId: user._id,
          associateNumber: associateNumber,
          identification: `ID-${user._id.toString().slice(-8)}`, // ID temporal
          address: '',
          city: '',
          joinDate: new Date(),
          status: 'active'
        });
        
        await newAssociate.save();
      }
    }
    
    res.json(user);
  } catch (error) {
    res.status(500).json({ message: 'Error al actualizar rol', error: error.message });
  }
});

// Perfil del usuario autenticado
app.get('/api/users/profile/me', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.userId).select('-password').populate('role');
    res.json(user);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener perfil', error: error.message });
  }
});

// Actualizar perfil propio
app.put('/api/users/profile/me', authMiddleware, async (req, res) => {
  try {
    const { firstName, lastName, phone } = req.body;
    const user = await User.findByIdAndUpdate(
      req.userId,
      { firstName, lastName, phone },
      { new: true }
    ).select('-password').populate('role');
    res.json(user);
  } catch (error) {
    res.status(500).json({ message: 'Error al actualizar perfil', error: error.message });
  }
});

// ==================== RUTAS DE ASOCIADOS ====================

// Listar asociados (solo admin puede ver todos)
app.get('/api/associates', authMiddleware, checkPermission('associates.read'), async (req, res) => {
  try {
    let query = {};
    // Si no es admin, solo ve su propio asociado
    if (req.user.role.name !== 'administrador') {
      query.userId = req.userId;
    }
    const associates = await Associate.find(query).populate('userId', 'firstName lastName email');
    res.json(associates);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener asociados', error: error.message });
  }
});

// ==================== AHORROS PERMANENTES ====================

// Registrar ahorro (solo admin puede crear)
app.post('/api/savings', authMiddleware, isAdmin, async (req, res) => {
  try {
    const saving = new Saving(req.body);
    await saving.save();
    res.status(201).json(saving);
  } catch (error) {
    res.status(500).json({ message: 'Error al registrar ahorro', error: error.message });
  }
});

// Listar ahorros
app.get('/api/savings', authMiddleware, checkPermission('savings.read'), async (req, res) => {
  try {
    let savings;
    if (req.user.role.name === 'administrador') {
      savings = await Saving.find().populate({
        path: 'associateId',
        populate: { path: 'userId', select: 'firstName lastName email' }
      });
    } else {
      // Solo ahorros de asociados del usuario
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id);
      savings = await Saving.find({ associateId: { $in: associateIds } }).populate({
        path: 'associateId',
        populate: { path: 'userId', select: 'firstName lastName email' }
      });
    }
    res.json(savings);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener ahorros', error: error.message });
  }
});

// Buscar ahorro
app.get('/api/savings/:id', authMiddleware, checkPermission('savings.read'), async (req, res) => {
  try {
    const saving = await Saving.findById(req.params.id).populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    if (!saving) {
      return res.status(404).json({ message: 'Ahorro no encontrado' });
    }
    
    // Verificar permisos si no es admin
    if (req.user.role.name !== 'administrador') {
      // Obtener el asociado sin populate para verificar userId
      const associate = await Associate.findById(saving.associateId._id || saving.associateId);
      
      if (!associate) {
        return res.status(404).json({ message: 'Asociado no encontrado' });
      }
      
      // Convertir userId a string para comparar
      const associateUserId = associate.userId ? associate.userId.toString() : null;
      
      if (!associateUserId || associateUserId !== req.userId) {
        return res.status(403).json({ message: 'No tienes permiso para ver este ahorro' });
      }
    }
    
    res.json(saving);
  } catch (error) {
    console.error('Error en GET /api/savings/:id', error);
    res.status(500).json({ message: 'Error al buscar ahorro', error: error.message });
  }
});

// ==================== CRÉDITOS ====================

// Listar todos los créditos (con permisos)
app.get('/api/credits', authMiddleware, checkPermission('credits.read'), async (req, res) => {
  try {
    let credits;
    if (req.user.role.name === 'administrador') {
      credits = await Credit.find().populate({
        path: 'associateId',
        populate: { path: 'userId', select: 'firstName lastName email' }
      });
    } else {
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id);
      credits = await Credit.find({ associateId: { $in: associateIds } }).populate({
        path: 'associateId',
        populate: { path: 'userId', select: 'firstName lastName email' }
      });
    }
    res.json(credits);
  } catch (error) {
    console.error('Error en GET /api/credits', error);
    res.status(500).json({ message: 'Error al obtener créditos', error: error.message });
  }
});

// Obtener un crédito específico por ID
app.get('/api/credits/:id', authMiddleware, checkPermission('credits.read'), async (req, res) => {
  try {
    const credit = await Credit.findById(req.params.id).populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    if (!credit) {
      return res.status(404).json({ message: 'Crédito no encontrado' });
    }
    
    if (req.user.role.name !== 'administrador') {
      const associate = await Associate.findById(credit.associateId._id || credit.associateId);
      
      if (!associate) {
        return res.status(404).json({ message: 'Asociado no encontrado' });
      }
      
      const associateUserId = associate.userId ? associate.userId.toString() : null;
      
      if (!associateUserId || associateUserId !== req.userId) {
        return res.status(403).json({ message: 'No tienes permiso para ver este crédito' });
      }
    }
    
    res.json(credit);
  } catch (error) {
    console.error('Error en GET /api/credits/:id', error);
    res.status(500).json({ message: 'Error al buscar crédito', error: error.message });
  }
});

// Crear un nuevo crédito (solo admin)
app.post('/api/credits', authMiddleware, isAdmin, async (req, res) => {
  try {
    const { associateId, amount, interestRate, term } = req.body;
    
    // Calcular pago mensual (fórmula simple)
    const monthlyRate = interestRate / 100 / 12;
    const monthlyPayment = amount * (monthlyRate * Math.pow(1 + monthlyRate, term)) / (Math.pow(1 + monthlyRate, term) - 1);
    
    const credit = new Credit({
      associateId,
      amount,
      interestRate,
      term,
      monthlyPayment: monthlyPayment.toFixed(2),
      balance: amount,
      status: 'active',
      approvalDate: new Date(),
    });
    
    await credit.save();
    
    // Poblar los datos antes de enviar la respuesta
    await credit.populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    res.status(201).json(credit);
  } catch (error) {
    console.error('Error en POST /api/credits', error);
    res.status(500).json({ message: 'Error al crear crédito', error: error.message });
  }
});

// Actualizar un crédito (solo admin)
app.put('/api/credits/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const credit = await Credit.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true }
    ).populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    if (!credit) {
      return res.status(404).json({ message: 'Crédito no encontrado' });
    }
    
    res.json(credit);
  } catch (error) {
    console.error('Error en PUT /api/credits/:id', error);
    res.status(500).json({ message: 'Error al actualizar crédito', error: error.message });
  }
});

// Eliminar un crédito (solo admin)
app.delete('/api/credits/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const credit = await Credit.findByIdAndDelete(req.params.id);
    
    if (!credit) {
      return res.status(404).json({ message: 'Crédito no encontrado' });
    }
    
    res.json({ message: 'Crédito eliminado exitosamente' });
  } catch (error) {
    console.error('Error en DELETE /api/credits/:id', error);
    res.status(500).json({ message: 'Error al eliminar crédito', error: error.message });
  }
});

// ==================== REFERIDOS ====================

// ==================== REFERIDOS (REEMPLAZA TODO EL BLOQUE EXISTENTE) ====================

// Listar todos los referidos con populate completo
app.get('/api/referrals', authMiddleware, checkPermission('referrals.read'), async (req, res) => {
  try {
    let referrals;
    if (req.user.role.name === 'administrador') {
      referrals = await Referral.find()
        .populate({
          path: 'referrerId',
          populate: { path: 'userId', select: 'firstName lastName email phone' }
        })
        .populate({
          path: 'referredId',
          populate: { path: 'userId', select: 'firstName lastName email phone' }
        })
        .sort({ date: -1 });
    } else {
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id);
      referrals = await Referral.find({ referrerId: { $in: associateIds } })
        .populate({
          path: 'referrerId',
          populate: { path: 'userId', select: 'firstName lastName email phone' }
        })
        .populate({
          path: 'referredId',
          populate: { path: 'userId', select: 'firstName lastName email phone' }
        })
        .sort({ date: -1 });
    }
    
    // Transformar los datos para que Flutter los entienda mejor
    const transformedReferrals = referrals.map(ref => {
      const referral = ref.toObject();
      
      // Transformar referrerId
      if (referral.referrerId && referral.referrerId.userId) {
        referral.referrerId = {
          _id: referral.referrerId._id,
          fullName: `${referral.referrerId.userId.firstName} ${referral.referrerId.userId.lastName}`,
          associateNumber: referral.referrerId.associateNumber,
          email: referral.referrerId.userId.email,
          phone: referral.referrerId.userId.phone,
          status: referral.referrerId.status
        };
      }
      
      // Transformar referredId
      if (referral.referredId && referral.referredId.userId) {
        referral.referredId = {
          _id: referral.referredId._id,
          fullName: `${referral.referredId.userId.firstName} ${referral.referredId.userId.lastName}`,
          associateNumber: referral.referredId.associateNumber,
          email: referral.referredId.userId.email,
          phone: referral.referredId.userId.phone,
          status: referral.referredId.status
        };
      }
      
      return referral;
    });
    
    res.json(transformedReferrals);
  } catch (error) {
    console.error('Error en GET /api/referrals', error);
    res.status(500).json({ message: 'Error al obtener referidos', error: error.message });
  }
});

// Obtener referido específico por ID con populate completo
app.get('/api/referrals/:id', authMiddleware, checkPermission('referrals.read'), async (req, res) => {
  try {
    const referral = await Referral.findById(req.params.id)
      .populate({
        path: 'referrerId',
        populate: { path: 'userId', select: 'firstName lastName email phone' }
      })
      .populate({
        path: 'referredId',
        populate: { path: 'userId', select: 'firstName lastName email phone' }
      });
    
    if (!referral) {
      return res.status(404).json({ message: 'Referido no encontrado' });
    }
    
    // Verificar permisos si no es admin
    if (req.user.role.name !== 'administrador') {
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id.toString());
      const referrerIdStr = referral.referrerId?._id?.toString();
      
      if (!associateIds.includes(referrerIdStr)) {
        return res.status(403).json({ message: 'No tienes permiso para ver este referido' });
      }
    }
    
    // Transformar los datos
    const transformedReferral = referral.toObject();
    
    // Transformar referrerId
    if (transformedReferral.referrerId && transformedReferral.referrerId.userId) {
      transformedReferral.referrerId = {
        _id: transformedReferral.referrerId._id,
        fullName: `${transformedReferral.referrerId.userId.firstName} ${transformedReferral.referrerId.userId.lastName}`,
        associateNumber: transformedReferral.referrerId.associateNumber,
        email: transformedReferral.referrerId.userId.email,
        phone: transformedReferral.referrerId.userId.phone,
        status: transformedReferral.referrerId.status
      };
    }
    
    // Transformar referredId
    if (transformedReferral.referredId && transformedReferral.referredId.userId) {
      transformedReferral.referredId = {
        _id: transformedReferral.referredId._id,
        fullName: `${transformedReferral.referredId.userId.firstName} ${transformedReferral.referredId.userId.lastName}`,
        associateNumber: transformedReferral.referredId.associateNumber,
        email: transformedReferral.referredId.userId.email,
        phone: transformedReferral.referredId.userId.phone,
        status: transformedReferral.referredId.status
      };
    }
    
    res.json(transformedReferral);
  } catch (error) {
    console.error('Error en GET /api/referrals/:id', error);
    res.status(500).json({ message: 'Error al buscar referido', error: error.message });
  }
});

// Crear un nuevo referido (solo admin)
app.post('/api/referrals', authMiddleware, isAdmin, async (req, res) => {
  try {
    const { referrerId, referredId, bonus, status } = req.body;
    
    // Verificar que ambos asociados existen
    const referrer = await Associate.findById(referrerId);
    const referred = await Associate.findById(referredId);
    
    if (!referrer) {
      return res.status(404).json({ message: 'El asociado referidor no existe' });
    }
    
    if (!referred) {
      return res.status(404).json({ message: 'El asociado referido no existe' });
    }
    
    const referral = new Referral({
      referrerId,
      referredId,
      date: new Date(),
      status: status || 'active',
      bonus: bonus || null
    });
    
    await referral.save();
    
    // Poblar antes de enviar la respuesta
    await referral.populate([
      {
        path: 'referrerId',
        populate: { path: 'userId', select: 'firstName lastName email phone' }
      },
      {
        path: 'referredId',
        populate: { path: 'userId', select: 'firstName lastName email phone' }
      }
    ]);
    
    // Transformar los datos
    const transformedReferral = referral.toObject();
    
    if (transformedReferral.referrerId && transformedReferral.referrerId.userId) {
      transformedReferral.referrerId = {
        _id: transformedReferral.referrerId._id,
        fullName: `${transformedReferral.referrerId.userId.firstName} ${transformedReferral.referrerId.userId.lastName}`,
        associateNumber: transformedReferral.referrerId.associateNumber,
        email: transformedReferral.referrerId.userId.email,
        phone: transformedReferral.referrerId.userId.phone,
        status: transformedReferral.referrerId.status
      };
    }
    
    if (transformedReferral.referredId && transformedReferral.referredId.userId) {
      transformedReferral.referredId = {
        _id: transformedReferral.referredId._id,
        fullName: `${transformedReferral.referredId.userId.firstName} ${transformedReferral.referredId.userId.lastName}`,
        associateNumber: transformedReferral.referredId.associateNumber,
        email: transformedReferral.referredId.userId.email,
        phone: transformedReferral.referredId.userId.phone,
        status: transformedReferral.referredId.status
      };
    }
    
    res.status(201).json(transformedReferral);
  } catch (error) {
    console.error('Error en POST /api/referrals', error);
    res.status(500).json({ message: 'Error al crear referido', error: error.message });
  }
});

// Actualizar un referido (solo admin)
app.put('/api/referrals/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const { status, bonus } = req.body;
    
    const referral = await Referral.findByIdAndUpdate(
      req.params.id,
      { status, bonus },
      { new: true }
    )
      .populate({
        path: 'referrerId',
        populate: { path: 'userId', select: 'firstName lastName email phone' }
      })
      .populate({
        path: 'referredId',
        populate: { path: 'userId', select: 'firstName lastName email phone' }
      });
    
    if (!referral) {
      return res.status(404).json({ message: 'Referido no encontrado' });
    }
    
    // Transformar los datos
    const transformedReferral = referral.toObject();
    
    if (transformedReferral.referrerId && transformedReferral.referrerId.userId) {
      transformedReferral.referrerId = {
        _id: transformedReferral.referrerId._id,
        fullName: `${transformedReferral.referrerId.userId.firstName} ${transformedReferral.referrerId.userId.lastName}`,
        associateNumber: transformedReferral.referrerId.associateNumber,
        email: transformedReferral.referrerId.userId.email,
        phone: transformedReferral.referrerId.userId.phone,
        status: transformedReferral.referrerId.status
      };
    }
    
    if (transformedReferral.referredId && transformedReferral.referredId.userId) {
      transformedReferral.referredId = {
        _id: transformedReferral.referredId._id,
        fullName: `${transformedReferral.referredId.userId.firstName} ${transformedReferral.referredId.userId.lastName}`,
        associateNumber: transformedReferral.referredId.associateNumber,
        email: transformedReferral.referredId.userId.email,
        phone: transformedReferral.referredId.userId.phone,
        status: transformedReferral.referredId.status
      };
    }
    
    res.json(transformedReferral);
  } catch (error) {
    console.error('Error en PUT /api/referrals/:id', error);
    res.status(500).json({ message: 'Error al actualizar referido', error: error.message });
  }
});

// Eliminar un referido (solo admin)
app.delete('/api/referrals/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const referral = await Referral.findByIdAndDelete(req.params.id);
    
    if (!referral) {
      return res.status(404).json({ message: 'Referido no encontrado' });
    }
    
    res.json({ message: 'Referido eliminado exitosamente' });
  } catch (error) {
    console.error('Error en DELETE /api/referrals/:id', error);
    res.status(500).json({ message: 'Error al eliminar referido', error: error.message });
  }
});

// Obtener estadísticas de referidos de un asociado
app.get('/api/referrals/stats/:associateId', authMiddleware, checkPermission('referrals.read'), async (req, res) => {
  try {
    const { associateId } = req.params;
    
    // Verificar permisos si no es admin
    if (req.user.role.name !== 'administrador') {
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id.toString());
      
      if (!associateIds.includes(associateId)) {
        return res.status(403).json({ message: 'No tienes permiso para ver estas estadísticas' });
      }
    }
    
    const total = await Referral.countDocuments({ referrerId: associateId });
    const active = await Referral.countDocuments({ 
      referrerId: associateId, 
      status: 'active' 
    });
    
    const referrals = await Referral.find({ referrerId: associateId });
    const totalBonus = referrals.reduce((sum, ref) => sum + (ref.bonus || 0), 0);
    
    res.json({
      total,
      active,
      inactive: total - active,
      totalBonus
    });
  } catch (error) {
    console.error('Error en GET /api/referrals/stats/:associateId', error);
    res.status(500).json({ message: 'Error al obtener estadísticas', error: error.message });
  }
});
// ==================== VENTAS ====================

// Listar todas las ventas
app.get('/api/sales', authMiddleware, checkPermission('sales.read'), async (req, res) => {
  try {
    let sales;
    if (req.user.role.name === 'administrador') {
      sales = await Sale.find().populate({
        path: 'associateId',
        populate: { path: 'userId', select: 'firstName lastName email' }
      }).sort({ date: -1 });
    } else {
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id);
      sales = await Sale.find({ associateId: { $in: associateIds } }).populate({
        path: 'associateId',
        populate: { path: 'userId', select: 'firstName lastName email' }
      }).sort({ date: -1 });
    }
    res.json(sales);
  } catch (error) {
    console.error('Error en GET /api/sales', error);
    res.status(500).json({ message: 'Error al obtener ventas', error: error.message });
  }
});

// Obtener una venta específica por ID
app.get('/api/sales/:id', authMiddleware, checkPermission('sales.read'), async (req, res) => {
  try {
    const sale = await Sale.findById(req.params.id).populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    if (!sale) {
      return res.status(404).json({ message: 'Venta no encontrada' });
    }
    
    // Verificar permisos si no es admin
    if (req.user.role.name !== 'administrador') {
      const associate = await Associate.findById(sale.associateId._id || sale.associateId);
      
      if (!associate) {
        return res.status(404).json({ message: 'Asociado no encontrado' });
      }
      
      const associateUserId = associate.userId ? associate.userId.toString() : null;
      
      if (!associateUserId || associateUserId !== req.userId) {
        return res.status(403).json({ message: 'No tienes permiso para ver esta venta' });
      }
    }
    
    res.json(sale);
  } catch (error) {
    console.error('Error en GET /api/sales/:id', error);
    res.status(500).json({ message: 'Error al buscar venta', error: error.message });
  }
});

// Crear una nueva venta (solo admin)
app.post('/api/sales', authMiddleware, isAdmin, async (req, res) => {
  try {
    const { associateId, products, paymentMethod } = req.body;
    
    // Calcular el total
    const total = products.reduce((sum, product) => {
      return sum + (product.quantity * product.price);
    }, 0);
    
    const sale = new Sale({
      associateId,
      products,
      total,
      paymentMethod,
      date: new Date(),
      status: 'completed',
    });
    
    await sale.save();
    
    // Poblar los datos antes de enviar la respuesta
    await sale.populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    res.status(201).json(sale);
  } catch (error) {
    console.error('Error en POST /api/sales', error);
    res.status(500).json({ message: 'Error al crear venta', error: error.message });
  }
});

// Actualizar una venta (solo admin)
app.put('/api/sales/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const sale = await Sale.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true }
    ).populate({
      path: 'associateId',
      populate: { path: 'userId', select: 'firstName lastName email' }
    });
    
    if (!sale) {
      return res.status(404).json({ message: 'Venta no encontrada' });
    }
    
    res.json(sale);
  } catch (error) {
    console.error('Error en PUT /api/sales/:id', error);
    res.status(500).json({ message: 'Error al actualizar venta', error: error.message });
  }
});

// Eliminar una venta (solo admin)
app.delete('/api/sales/:id', authMiddleware, isAdmin, async (req, res) => {
  try {
    const sale = await Sale.findByIdAndDelete(req.params.id);
    
    if (!sale) {
      return res.status(404).json({ message: 'Venta no encontrada' });
    }
    
    res.json({ message: 'Venta eliminada exitosamente' });
  } catch (error) {
    console.error('Error en DELETE /api/sales/:id', error);
    res.status(500).json({ message: 'Error al eliminar venta', error: error.message });
  }
});

// ==================== DASHBOARD ====================

app.get('/api/dashboard', authMiddleware, checkPermission('dashboard.read'), async (req, res) => {
  try {
    let dashboardData;
    
    if (req.user.role.name === 'administrador') {
      // Admin ve todo
      const totalAssociates = await Associate.countDocuments();
      const totalSavings = await Saving.aggregate([{ $group: { _id: null, total: { $sum: '$amount' } } }]);
      const totalCredits = await Credit.aggregate([{ $group: { _id: null, total: { $sum: '$amount' } } }]);
      const totalSales = await Sale.aggregate([{ $group: { _id: null, total: { $sum: '$total' } } }]);
      
      dashboardData = {
        totalAssociates,
        totalSavings: totalSavings[0]?.total || 0,
        totalCredits: totalCredits[0]?.total || 0,
        totalSales: totalSales[0]?.total || 0,
        activeCredits: await Credit.countDocuments({ status: 'active' }),
        recentSales: await Sale.find().sort({ date: -1 }).limit(5)
      };
    } else {
      // Usuario ve solo sus datos
      const userAssociates = await Associate.find({ userId: req.userId });
      const associateIds = userAssociates.map(a => a._id);
      
      const totalSavings = await Saving.aggregate([
        { $match: { associateId: { $in: associateIds } } },
        { $group: { _id: null, total: { $sum: '$amount' } } }
      ]);
      
      const totalCredits = await Credit.aggregate([
        { $match: { associateId: { $in: associateIds } } },
        { $group: { _id: null, total: { $sum: '$amount' } } }
      ]);
      
      dashboardData = {
        totalSavings: totalSavings[0]?.total || 0,
        totalCredits: totalCredits[0]?.total || 0,
        activeCredits: await Credit.countDocuments({ 
          associateId: { $in: associateIds }, 
          status: 'active' 
        }),
        recentActivity: await Saving.find({ associateId: { $in: associateIds } })
          .sort({ date: -1 })
          .limit(5)
      };
    }
    
    res.json(dashboardData);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener dashboard', error: error.message });
  }
});

app.get('/api/dashboard/metrics/:category', authMiddleware, isAdmin, async (req, res) => {
  try {
    const metrics = await DashboardMetric.find({ category: req.params.category });
    res.json(metrics);
  } catch (error) {
    res.status(500).json({ message: 'Error al obtener métricas', error: error.message });
  }
});

// ==================== SEED DATA ====================
app.post('/api/seed', async (req, res) => {
  try {
    await Role.deleteMany({});
    const roles = await Role.insertMany([
      { 
        name: 'administrador', 
        description: 'Administrador del sistema', 
        permissions: ['all'] 
      },
      { 
        name: 'asociado', 
        description: 'Asociado', 
        permissions: [
          'savings.read',
          'credits.read', 
          'referrals.read',
          'sales.read', 
          'profile.read', 
          'profile.update',
          'dashboard.read'
        ] 
      }
    ]);
    res.json({ message: 'Datos iniciales creados', roles });
  } catch (error) {
    res.status(500).json({ message: 'Error al crear datos', error: error.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Servidor corriendo en puerto ${PORT}`);
});