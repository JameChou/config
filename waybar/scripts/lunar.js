const now = new Date();
const lunar = new Intl.DateTimeFormat('zh-CN-u-ca-chinese', {
  month: 'long',
  day: 'numeric',
}).formatToParts(now);
const month = lunar.find(part => part.type === 'month').value;
const day = Number(lunar.find(part => part.type === 'day').value);
const digits = '一二三四五六七八九';
const date = day % 10 === 0
  ? ['初十', '二十', '三十'][day / 10 - 1]
  : ['初', '十', '廿'][Math.floor(day / 10)] + digits[day % 10 - 1];
const period = now.getHours() < 12 ? '上午' : '下午';
const hour = String(now.getHours() % 12 || 12).padStart(2, '0');
const minute = String(now.getMinutes()).padStart(2, '0');
console.log(`·  农历${month}${date}  ·  ${period} ${hour}:${minute}`);
