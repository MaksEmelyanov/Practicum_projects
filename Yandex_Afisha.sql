/*Часть 1. Анализ данных с помощью SQL и создание дашборда в DataLens. Знакомство с данными*/

/*1.1 Проверка типов данных и взаимосвязь между таблицами*/

SELECT
	table_name,
	column_name,
	data_type
FROM information_schema.COLUMNS 
WHERE table_schema = 'afisha' AND table_name IN ('purchases', 'events', 'venues', 'city', 'regions')
ORDER BY table_name 

/*table_name|column_name           |data_type                  |
----------+----------------------+---------------------------+
city      |city_id               |integer                    |
city      |region_id             |integer                    |
city      |city_name             |character varying          |
events    |venue_id              |integer                    |
events    |event_name_code       |character varying          |
events    |event_type_description|character varying          |
events    |event_type_main       |character varying          |
events    |organizers            |character varying          |
events    |event_id              |integer                    |
events    |city_id               |integer                    |
purchases |revenue               |real                       |
purchases |total                 |real                       |
purchases |created_dt_msk        |timestamp without time zone|
purchases |created_ts_msk        |timestamp without time zone|
purchases |event_id              |integer                    |
purchases |age_limit             |integer                    |
purchases |tickets_count         |integer                    |
purchases |service_name          |character varying          |
purchases |cinema_circuit        |character varying          |
purchases |currency_code         |character varying          |
purchases |device_type_canonical |character varying          |
purchases |user_id               |character varying          |
purchases |order_id              |integer                    |
regions   |region_id             |integer                    |
regions   |region_name           |character varying          |
venues    |venue_id              |integer                    |
venues    |venue_name            |character varying          |
venues    |address               |character varying          |*/

SELECT
	table_name,
	column_name,
	constraint_name 
FROM information_schema.key_column_usage
WHERE table_schema = 'afisha'

/*table_name|column_name|constraint_name         |
----------+-----------+------------------------+
city      |city_id    |city_pkey               |
city      |region_id  |city_region_id_fkey     |
events    |city_id    |events_city_id_fkey     |
events    |event_id   |events_pkey             |
events    |venue_id   |events_venue_id_fkey    |
purchases |event_id   |purchases_event_id_fkey |
purchases |event_id   |purchases_event_id_fkey1|
purchases |order_id   |purchases_pkey          |
regions   |region_id  |regions_pkey            |
venues    |venue_id   |venues_pkey             |*/

-- Типы данных в столбцах предствлены верно.
-- Связи в данных (схема ключей):

-- Первичные ключи (уникальные ID): city.city_id, events.event_id, purchases.order_id, regions.region_id, venues.venue_id.
-- Основные внешние ключи: purchases.event_id, events.city_id , events.venue_id.

/*1.2 Изучаем основные таблицы на пропуски*/

SELECT 
	COUNT(*) AS total_orders, 
	COUNT(DISTINCT user_id) AS unique_users
FROM afisha.purchases

/*total_orders|unique_users|
------------+------------+
      292034|       22000|*/

-- Общее количество заказов: 292 034 
-- Количество уникальных пользователей: 22 000

SELECT
	COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
	COUNT(*) FILTER (WHERE created_dt_msk IS NULL) AS null_created_dt,
	COUNT(*) FILTER (WHERE event_id IS NULL) AS null_event_id,
	COUNT(*) FILTER (WHERE revenue IS NULL) AS null_revenue,
	COUNT(*) FILTER (WHERE service_name IS NULL) AS null_service,
	COUNT(*) FILTER (WHERE tickets_count IS NULL) AS null_ticket
FROM afisha.purchases 

/*null_order_id|null_created_dt|null_event_id|null_revenue|null_service|null_ticket|
-------------+---------------+-------------+------------+------------+-----------+
            0|              0|            0|           0|           0|          0|*/

-- В ключевых столбцах таблицы purchases пропусков не обнаружено.

SELECT
	COUNT(*) FILTER (WHERE event_id IS NULL) AS null_event_id,
	COUNT(*) FILTER (WHERE organizers IS NULL) AS null_organizers,
	COUNT(*) FILTER (WHERE event_type_main IS NULL) AS null_type
FROM afisha.events 

/*null_event_id|null_organizers|null_type|
-------------+---------------+---------+
            0|              0|        0|*/

-- В ключевых столбцах таблицы events пропусков не обнаружено.

/*1.3 Основные моменты для дальнейшего исследования*/

SELECT
	age_limit,
	COUNT(*) AS count_cat
FROM afisha.purchases
GROUP BY age_limit
ORDER BY count_cat DESC

/*age_limit|count_cat|
---------+---------+
       16|    78864|
       12|    62861|
        0|    61731|
        6|    52403|
       18|    36175|*/

-- Категории мероприятий с возрастными ограничениями 16+ и 12+ являются самыми популярными


SELECT 
	device_type_canonical ,
	COUNT(*)  AS count_device,
	ROUND(COUNT(*) / SUM(COUNT(*)) OVER(),4) AS share_device
FROM afisha.purchases
GROUP BY device_type_canonical 
ORDER BY count_device DESC

/*device_type_canonical|count_device|share_device|
---------------------+------------+------------+
mobile               |      232679|      0.7968|
desktop              |       58170|      0.1992|
tablet               |        1180|      0.0040|
tv                   |           3|      0.0000|
other                |           2|      0.0000|*/

-- В данных представлено пять типов устройств. 
-- Мобильные устройства и стационарные компьютеры являются самыми популярными устройствами.
-- Доля мобильных устройств: 0.80
-- Доля стационарных устройств: 0.20

SELECT 
	currency_code,
	COUNT(*) AS count_currency
FROM afisha.purchases
GROUP BY currency_code 
ORDER BY count_currency DESC

/*currency_code|count_currency|
-------------+--------------+
rub          |        286961|
kzt          |          5073|*/

-- В данных представлено два типа валют: российские рубли и казахстанские тенге. 
-- Рублевых операций: 286 961
-- Операций с тенге: 5 073

SELECT
	currency_code,
	ROUND(AVG(revenue)::numeric,2) AS avg_revenue,
	MIN(revenue) AS min_revenue,
	MAX(revenue) AS max_revenue,
	PERCENTILE_DISC(0.25) WITHIN GROUP (ORDER BY revenue) AS perc_025,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY revenue) AS median,
	PERCENTILE_DISC(0.75) WITHIN GROUP (ORDER BY revenue) AS perc_075,
	ROUND(stddev(revenue)::numeric,2) AS std
FROM afisha.purchases
GROUP BY currency_code 
/*currency_code|avg_revenue|min_revenue|max_revenue|perc_025|median |perc_075|std    |
-------------+-----------+-----------+-----------+--------+-------+--------+-------+
kzt          |    4995.31|        0.0|   26425.86|   518.1|3698.83| 7397.66|4916.64|
rub          |     547.57|     -90.76|   81174.54|  113.95| 346.18|  791.38| 870.62|*/

-- Изучаем стастистическую информацю по полю revenue в разрезе валют.
-- Для рублевых заказов присутствует отрицательное значение.
-- Среднее 547.57 выше медианы 346.18, наблюдается правосторонняя ассиметрия, из-за высоких значений среднее тенется вверх.
-- В данных присутствуют аномальные значения, на это указывает высокое максимальное значение - 81 174.
-- Для тенге так же наблюдается правостороння ассиметрия, при средней выручке - 4995, медианное значение - 3698

SELECT 
	service_name
FROM afisha.purchases
GROUP BY service_name 
HAVING COUNT(*) > 1

-- Неявных дубликатов в названии операторов не обнаружено

SELECT
	service_name,
	COUNT(*) AS total_orders
FROM afisha.purchases
GROUP BY service_name 
ORDER BY total_orders  DESC

/*service_name          |total_orders|
----------------------+------------+
Билеты без проблем    |       63932|
Лови билет!           |       41338|
Билеты в руки         |       40500|
Мой билет             |       34965|
Облачко               |       26730|
Лучшие билеты         |       17872|
Весь в билетах        |       16910|
Прачечная             |       10385|
Край билетов          |        6238|
Тебе билет!           |        5242|
Яблоко                |        5057|
Дом культуры          |        4514|
За билетом!           |        2877|
Городской дом культуры|        2747|
Show_ticket           |        2208|
Мир касс              |        2171|
Быстробилет           |        2010|
Выступления.ру        |        1621|
Восьмёрка             |        1126|
Crazy ticket!         |         796|
Росбилет              |         544|
Шоу начинается!       |         499|
Быстрый кассир        |         381|
Радио ticket          |         380|
Телебилет             |         321|
КарандашРУ            |         133|
Реестр                |         130|
Билет по телефону     |          85|
Вперёд!               |          81|
Дырокол               |          74|
Кино билет            |          67|
Цвет и билет          |          61|
Тех билет             |          22|
Лимоны                |           8|
Зе Бест!              |           5|
Билеты в интернете    |           4|*/


-- По результатам видно, что заказы между операторами распределены неравномерно, у каких-то операторов слишком много заказов, у некоторых их достаточно мало.
-- Набольшее количество заказов у оператора Билеты без проблем  - 63 932, минимальное у Билеты в интернете - 4.


SELECT 
	COUNT(DISTINCT event_id) AS unique_event_id,
	COUNT(DISTINCT event_name_code) AS unique_name_code
FROM afisha.events

/*unique_event_id|unique_name_code|
---------------+----------------+
          22484|           15287|*/

-- Количество уникальных событий по event_id больше, чем по идентификатору названия события event_name_code,
-- потому что одно и тоже событие могло проводиться в разных городах на разных площадках.


SELECT
	COUNT(DISTINCT c.city_id) AS unique_city,
	COUNT(DISTINCT r.region_id) AS unique_region
FROM afisha.city AS c 
JOIN afisha.regions AS r ON c.region_id = r.region_id 

/*unique_city|unique_region|
-----------+-------------+
        353|           81|*/

-- В данных представлено 353 города и 81 регион.


SELECT
	MIN(created_dt_msk)::date AS min_date,
	MAX(created_dt_msk)::date AS max_date
FROM afisha.purchases

/*min_date  |max_date  |
----------+----------+
2024-06-01|2024-10-31|*/

-- Данные охватывают весь летний период и два месяца осени 2024 года.
-- Это нужно учитывать, поскольку популярность событий разного типа может меняться в зависимости от времени года. 
-- Помимо этого, одна из задач проекта — исследование влияния сезонности на предпочтения пользователей.


/*1.4 Получение ключевых показателей сервиса*/

SELECT
    currency_code,
    SUM(revenue) as total_revenue,
    COUNT(order_id) as total_orders,
    AVG(revenue) as avg_revenue_per_order,
    COUNT(DISTINCT user_id) as total_users
FROM afisha.purchases
GROUP BY currency_code
ORDER BY total_revenue DESC


/*currency_code|total_revenue|total_orders|avg_revenue_per_order|total_users|
-------------+-------------+------------+---------------------+-----------+
rub          |    157130432|      286961|     547.570922412914|      21422|
kzt          |     25340978|        5073|    4995.309819793927|       1362|*/

/*Заказов билетов в казахстанских тенге намного меньше, чем в российских рублях — чуть меньше 2%. 
 Однако при дальнейшем анализе их всё равно следует учитывать.*/


/*1.5 Изучение распределения выручки в разрезе устройств для рублевых заказов*/

SELECT
    device_type_canonical,
    SUM(revenue) as total_revenue,
    COUNT(order_id) as total_orders,
    AVG(revenue) as avg_revenue_per_order,
    ROUND(SUM(revenue::numeric) / (SELECT SUM(revenue::numeric) FROM afisha.purchases WHERE currency_code = 'rub'),3) as revenue_share
FROM afisha.purchases
WHERE currency_code = 'rub'
group by device_type_canonical
ORDER BY revenue_share DESC

/*device_type_canonical|total_revenue|total_orders|avg_revenue_per_order|revenue_share|
---------------------+-------------+------------+---------------------+-------------+
mobile               |    124633528|      229021|    544.1976894989267|        0.793|
desktop              |     31851612|       56759|    561.1687862756498|        0.203|
tablet               |     640988.7|        1176|    545.0581287524733|        0.004|
other                |    5133.7603|           2|   2566.8800659179688|        0.000|
tv                   |      1299.16|           3|    433.0533447265625|        0.000|*/

-- По результатам видно, что основная часть выручки приходится на мобильные устройства и стационарные компьютеры. 
-- Доля остальных устройств в структуре выручки минимальна и составляет меньше процента.

/*1.6 Изучение распределения выручки в разрезе типа мероприятий для рублевых заказов*/

SELECT 
	e.event_type_main,
	SUM(p.revenue) AS total_revenue,
	COUNT(order_id) AS total_orders,
	ROUND(AVG(p.revenue::numeric),2) AS avg_revenue_per_order,
	COUNT(DISTINCT e.event_name_code) AS total_event_name,
	ROUND(AVG(p.tickets_count::numeric),2) AS avg_tickets,
	ROUND(SUM(p.revenue)::numeric / SUM(p.tickets_count),2) AS avg_ticket_revenue,
	ROUND(SUM(p.revenue)::numeric / (SELECT sum(revenue::numeric)FROM afisha.purchases WHERE currency_code = 'rub'),3) AS revenue_share
FROM afisha.events AS e 
LEFT JOIN afisha.purchases AS p ON e.event_id = p.event_id 
WHERE p.currency_code ='rub'
GROUP BY e.event_type_main 
ORDER BY total_orders DESC

/*event_type_main|total_revenue|total_orders|avg_revenue_per_order|total_event_name|avg_tickets|avg_ticket_revenue|revenue_share|
---------------+-------------+------------+---------------------+----------------+-----------+------------------+-------------+
концерты       |     88705368|      112418|               789.09|            6014|       2.66|            296.97|        0.565|
театр          |     37141692|       67733|               548.36|            4352|       2.76|            198.67|        0.236|
другое         |     15579650|       64572|               241.28|            3807|       2.76|             87.27|        0.099|
спорт          |    3466726.8|       21700|               159.75|             785|       3.05|             52.32|        0.022|
стендап        |    9547247.0|       13421|               711.36|             420|       2.99|            237.76|        0.061|
выставки       |    1135886.1|        4873|               233.10|             279|       2.56|             91.12|        0.007|
ёлки           |    1549355.5|        2006|               772.36|             173|       3.34|            231.08|        0.010|
фильм          |    3084.8103|         238|                12.96|              19|       2.66|              4.88|        0.000|*/


-- Основной вклад в выручку платформы даёт категория «Концерты» — на неё приходится 56,5% всей выручки при доле заказов 112 418. 
-- Следом идут «Театр» (23,6%) и «Другое» (9,9%).
-- При этом категория «Фильм» практически не влияет на выручку: её доля составляет менее 0,01% при 238 заказах.
-- Вывод и рекомендация. Низкая выручка по фильмам, вероятно, связана с тем, что пользователи чаще покупают билеты напрямую на сайтах кинотеатров, минуя платформу. 
-- С учётом этого развитие категории «Фильм» в ближайшее время нецелесообразно. 
-- Приоритет стоит сместить на категории с высокой выручкой и средним чеком — прежде всего на «Концерты» и «Театр».

/*1.7 Динамика изменения ключевых метрик и параметров для рублевых заказов в недельной динамике*/


SELECT
	DATE_TRUNC('week', created_dt_msk::date)::date AS week,
	SUM(revenue) AS total_revenue, 
	COUNT(order_id) AS total_orders,
	COUNT(DISTINCT user_id) AS total_users,
	ROUND(SUM(revenue)::numeric / COUNT(order_id),2) AS revenue_per_order
FROM afisha.purchases
WHERE currency_code ='rub'
GROUP BY DATE_TRUNC('week', created_dt_msk::date)::date 
ORDER BY week

/*week      |total_revenue|total_orders|total_users|revenue_per_order|
----------+-------------+------------+-----------+-----------------+
2024-05-27|     911625.7|        2024|        805|           450.41|
2024-06-03|    3989499.0|        7589|       2238|           525.70|
2024-06-10|    4160552.8|        7431|       2153|           559.89|
2024-06-17|    4612188.5|        8043|       2143|           573.44|
2024-06-24|    4243699.5|        7362|       2032|           576.43|
2024-07-01|    5159818.0|        8995|       2296|           573.63|
2024-07-08|    5511003.5|        8980|       2310|           613.70|
2024-07-15|    5580839.5|        8836|       2406|           631.60|
2024-07-22|    5457105.0|        9347|       2421|           583.83|
2024-07-29|    5846354.0|       10536|       2492|           554.89|
2024-08-05|    6235618.0|        9642|       2546|           646.71|
2024-08-12|    6081583.5|        9719|       2596|           625.74|
2024-08-19|    5823034.0|       10488|       2654|           555.21|
2024-08-26|    5701595.5|       10157|       2527|           561.35|
2024-09-02|    6926397.0|       15642|       3075|           442.81|
2024-09-09|    8349239.5|       15706|       3431|           531.60|
2024-09-16|    9044700.0|       16599|       3509|           544.89|
2024-09-23|    9865479.0|       17554|       3768|           562.01|
2024-09-30|     11440865|       23031|       4071|           496.76|
2024-10-07|     10978249|       19420|       4118|           565.30|
2024-10-14|     12096955|       22438|       4420|           539.13|
2024-10-21|     12207041|       22810|       4475|           535.16|
2024-10-28|    6907851.0|       14612|       3019|           472.75|*/

/*Динамика выручки по неделям (май–октябрь 2024)
Пик активности — неделя 21 октября: выручка превысила 12 млн ₽ (~7% от выручки за весь период). Вероятная причина — приезд известного артиста. 
После пика выручка снизилась, но оставалась выше среднего уровня за период.
Выручка растёт вместе с числом заказов — эти показатели взаимосвязаны, но при анализе важно учитывать и средний чек: 
итоговую выручку формируют именно два фактора — количество заказов и чек.
Отдельно выделяется неделя 2 сентября: средний чек упал (~443 ₽ против ~560–630 ₽ в соседние недели), при этом число заказов и выручка выросли. 
Возможные причины — скидки на билеты или отказ пользователей от сопутствующих покупок (мерч исполнителя).*/

/*1.8 Топ 7 регионов по значению общей выручки для рублевых заказов*/

SELECT
	r.region_name,
	SUM(p.revenue) AS total_revenue,
	COUNT(p.order_id) AS total_orders,
	COUNT(DISTINCT p.user_id) AS total_users,
	SUM(p.tickets_count) AS total_tickets,
	ROUND(SUM(p.revenue)::numeric / SUM(p.tickets_count),2) AS one_ticket_cost
FROM afisha.regions AS r
LEFT JOIN afisha.city AS c ON r.region_id = c.region_id
LEFT JOIN afisha.events AS e ON c.city_id = e.city_id 
LEFT JOIN afisha.purchases AS p ON e.event_id = p.event_id
WHERE p.currency_code = 'rub'
GROUP BY r.region_name
ORDER BY total_revenue DESC
LIMIT 7

/*region_name         |total_revenue|total_orders|total_users|total_tickets|one_ticket_cost|
--------------------+-------------+------------+-----------+-------------+---------------+
Каменевский регион  |     61555204|       91634|      10646|       253393|         242.92|
Североярская область|     25453390|       44282|       6735|       125204|         203.30|
Озернинский край    |    9793663.0|       10502|       2488|        29621|         330.63|
Широковская область |    9543778.0|       16538|       3278|        46977|         203.16|
Малиновоярский округ|    5955931.0|        6634|       1902|        17465|         341.02|
Яблоневская область |    3692395.8|        6197|       1431|        16589|         222.58|
Светополянский округ|    3425867.5|        7632|       1683|        20434|         167.66|*/

--Жёсткая концентрация выручки. На топ‑7 регионов приходится вся основная масса денег, но распределение неравномерное:
-- лидер («Каменевский регион») приносит почти в 2,5 раза больше выручки, чем второй («Североярская область»), и в 10 раз больше, чем замыкающий список. 
-- Самый дорогой билет в среднем — в «Малиновоярском округе» (341 ₽), но выручка там низкая, потому что мало заказов. 
-- А лидер по выручке («Каменевский») держится на большом объёме (253 тыс. билетов) при умеренной цене (243 ₽). 
-- Эффективность привлечения пользователей. В «Каменевском регионе» на 1 пользователя приходится больше всего билетов (около 24 билетов на пользователя), 
-- а в «Североярской области» — заметно меньше. Это может означать либо более высокую вовлечённость аудитории, либо больше групповых покупок/семейных билетов.
















