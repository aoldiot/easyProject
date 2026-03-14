export interface users {
  id: string;
  email: string;
  password: string;
  name: string;
  email: string;
  phone: string;
  avatar: { small: string; medium: string };
  bio: string;
  position: string;
  department: string;
  isActive: boolean;
  currentOrganizationId: string;
  lastLoginAt: Date;
  users?: users;
  organizations?: organizations[];
  userOrganizations?: userOrganizations[];
  tasks?: tasks[];
  taskHistories?: taskHistories[];
  pointsFormulas?: pointsFormulas[];
}

export interface organizations {
  id: string;
  name: string;
  description: string;
  isActive: boolean;
  users?: users;
  userOrganizations?: userOrganizations[];
}

export interface userOrganizations {
  id: string;
  role: 'owner' | 'admin' | 'member' | 'viewer';
  permissions: string;
  joinedAt: Date;
  isActive: boolean;
  isPending: boolean;
  users?: users;
  organizations?: organizations;
}

export interface projects {
  id: string;
  name: string;
  identifier: string;
  description: string;
  projectLead: string;
  startTime: Date;
  endTime: Date;
  members: string;
  priority: 'low' | 'medium' | 'high' | 'urgent';
  status: 'todo' | 'inProgress' | 'done' | 'blocked' | 'cancelled' | 'closed';
  pointsFormulas?: pointsFormulas;
  tasks?: tasks[];
}

export interface tasks {
  id: string;
  title: string;
  taskType: 'task' | 'bug';
  assignee: string;
  startTime: Date;
  endTime: Date;
  priority: 'low' | 'medium' | 'high' | 'urgent';
  status: 'todo' | 'inProgress' | 'done' | 'blocked' | 'cancelled' | 'closed';
  description: string;
  parentTaskId: string;
  subtaskIds: string;
  progress: number;
  icon: string;
  attachments: string;
  projects?: projects;
  users?: users;
  taskHistories?: taskHistories[];
}

export interface taskHistories {
  id: string;
  taskId: string;
  action: 'create' | 'update' | 'assign' | 'statusChange' | 'priorityChange' | 'addComment' | 'delete';
  description: string;
  comment: string;
  commentImages: { thumbnail: string; medium: string };
  createdTime: Date;
  tasks?: tasks;
  users?: users;
}

export interface pointsFormulas {
  id: string;
  name: string;
  description: string;
  formula: string;
  isActive: boolean;
  createdBy: string;
  users?: users;
  projects?: projects[];
}

export interface CreateUpdateusersDto {
  email: string;
  password: string;
  name: string;
  email: string;
  phone: string;
  avatar: { small: string; medium: string };
  bio: string;
  position: string;
  department: string;
  isActive: boolean;
  currentOrganizationId: string;
  lastLoginAt: Date;
  usersId?: string;
}

export interface CreateUpdateorganizationsDto {
  name: string;
  description: string;
  isActive: boolean;
  usersId?: string;
}

export interface CreateUpdateuserOrganizationsDto {
  role: 'owner' | 'admin' | 'member' | 'viewer';
  permissions: string;
  joinedAt: Date;
  isActive: boolean;
  isPending: boolean;
  usersId?: string;
  organizationsId?: string;
}

export interface CreateUpdateprojectsDto {
  name: string;
  identifier: string;
  description: string;
  projectLead: string;
  startTime: Date;
  endTime: Date;
  members: string;
  priority: 'low' | 'medium' | 'high' | 'urgent';
  status: 'todo' | 'inProgress' | 'done' | 'blocked' | 'cancelled' | 'closed';
  pointsFormulasId?: string;
}

export interface CreateUpdatetasksDto {
  title: string;
  taskType: 'task' | 'bug';
  assignee: string;
  startTime: Date;
  endTime: Date;
  priority: 'low' | 'medium' | 'high' | 'urgent';
  status: 'todo' | 'inProgress' | 'done' | 'blocked' | 'cancelled' | 'closed';
  description: string;
  parentTaskId: string;
  subtaskIds: string;
  progress: number;
  icon: string;
  attachments: string;
  projectsId?: string;
  usersId?: string;
}

export interface CreateUpdatetaskHistoriesDto {
  taskId: string;
  action: 'create' | 'update' | 'assign' | 'statusChange' | 'priorityChange' | 'addComment' | 'delete';
  description: string;
  comment: string;
  commentImages: { thumbnail: string; medium: string };
  createdTime: Date;
  tasksId?: string;
  usersId?: string;
}

export interface CreateUpdatepointsFormulasDto {
  name: string;
  description: string;
  formula: string;
  isActive: boolean;
  createdBy: string;
  usersId?: string;
}
