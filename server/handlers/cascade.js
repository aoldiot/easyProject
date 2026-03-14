const { Pool } = require('pg');

// 创建PostgreSQL连接池
const pool = new Pool({
  user: process.env.DATABASE_USER || 'postgres',
  host: process.env.DATABASE_HOST || 'localhost',
  database: process.env.DATABASE_NAME || 'easyproject',
  password: process.env.DATABASE_PASSWORD || 'easyproject',
  port: process.env.DATABASE_PORT || 5432,
});

module.exports = async (req, res, manifest) => {
  try {
    const { table, id } = req.params;
    
    // 验证表名，防止SQL注入
    const allowedTables = ['tasks', 'projects', 'users', 'organizations', 'taskHistories', 'pointsFormulas'];
    if (!allowedTables.includes(table)) {
      return res.status(400).json({ 
        success: false, 
        message: '不支持的表名' 
      });
    }
    
    // 连接PostgreSQL数据库并执行删除操作
    // 注意：表名不能使用参数占位符，只能使用字符串拼接
    const result = await pool.query(`DELETE FROM ${table} WHERE id = $1`, [id]);
    
    if (result.rowCount === 0) {
      return res.status(404).json({ 
        success: false, 
        message: '未找到数据' 
      });
    }
    
    res.json({ 
      success: true, 
      message: '删除成功',
      deletedCount: result.rowCount,
      deletedId: id 
    });
    
  } catch (error) {
    console.error('删除时发生错误:', error);
    res.status(500).json({ 
      success: false, 
      message: '删除失败',
      error: error.message 
    });
  }
};
