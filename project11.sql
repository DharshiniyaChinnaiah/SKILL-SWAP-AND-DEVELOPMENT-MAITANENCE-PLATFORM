--1)QUESTION
--FIND THE USERS WHO HAS NEVER SENT THE EXCHANGE REQUESTS BUT HAVE RECEIVED EXCHANGE REQUESTS FROM OTHER USERS?
--ANS
SELECT * FROM users u WHERE NOT EXISTS (SELECT 1 FROM exchange_requests e 
 WHERE e.sender_id = u.user_id) OR EXISTS (SELECT 1 FROM exchange_requests e WHERE 
  e.receiver_id = u.user_id);


 --2)QUESTION 
 --IDENTIFY USERS WHO HAVE TAUGHT ATLEAST THREE DIFF SKILLS COMPLETED MULTIPLE EXCHANGE SESSIONS,AND 
 --RECEIVED AN AVERAGE REVIEW RATING ABOVE 4?
 --ANS
SELECT user_id, COUNT(DISTINCT skill_id)
FROM user_skills
WHERE skill_type = 'Offer'
GROUP BY user_id
HAVING COUNT(DISTINCT skill_id) >= 3;
AND(SELECT COUNT(*)FROM exchange_requests e
JOIN sessions s ON e.request_id = s.request_id
WHERE (e.sender_id = u.user_id OR e.receiver_id = u.user_id)
AND s.session_status = 'Completed') >= 2
AND(SELECT AVG(rating)FROM reviews
 WHERE reviewed_user_id = u.user_id) > 4; 
 


 --3)QUESTION
 --IDENTIFY USERS WHO HAVE REPEATEDLY SENT EXCHANGE REQUESTS TO SAME PERSON FOR THE SAME SKILL?
 --ANS










 --4)QUESTION
 --Top Performing Users: Rank users based on their completed sessions,
 --average review ratings, and number of different skills they have taught?
 --ANS
 SELECT u.user_id, u.name,
COUNT(DISTINCT s.session_id) AS completed_sessions,
AVG(r.rating) AS avg_rating,
COUNT(DISTINCT us.skill_id) AS skills_taught
FROM users u
LEFT JOIN exchange_requests e
ON u.user_id IN (e.sender_id, e.receiver_id)
LEFT JOIN sessions s
ON e.request_id = s.request_id
AND s.session_status = 'Completed'
LEFT JOIN reviews r
ON u.user_id = r.reviewed_user_id
LEFT JOIN user_skills us
ON u.user_id = us.user_id
AND us.skill_type = 'Teaching'
GROUP BY u.user_id, u.name
ORDER BY completed_sessions DESC, avg_rating DESC, skills_taught DESC;

--5)QUESTION
--Find exchange requests that have remained pending for a long period without being accepted or rejected?
--ANS
SELECT *
FROM exchange_requests
WHERE request_status = 'Pending'
AND request_date < CURRENT_DATE - INTERVAL '30 days';

--6)QUESTION
--Categorize users into Beginner, Intermediate, Advanced and Expert levels
--based on their completed sessions and average review ratings.
--ANS
SELECT u.user_id, u.name,
CASE
    WHEN COUNT(s.session_id) >= 20 AND AVG(r.rating) >= 4.5 THEN 'Expert'
    WHEN COUNT(s.session_id) >= 10 AND AVG(r.rating) >= 4 THEN 'Advanced'
    WHEN COUNT(s.session_id) >= 5 THEN 'Intermediate'
    ELSE 'Beginner'
END AS reputation
FROM users u
LEFT JOIN exchange_requests e
ON u.user_id IN (e.sender_id, e.receiver_id)
LEFT JOIN sessions s
ON e.request_id = s.request_id
AND s.session_status = 'Completed'
LEFT JOIN reviews r
ON u.user_id = r.reviewed_user_id
GROUP BY u.user_id, u.name;


--7)QUESTION
-- Identify which skill categories contribute the most to
--successful exchanges by comparing total requests, completed sessions, and average user ratings.
--ANS
SELECT c.category_name,
COUNT(DISTINCT e.request_id) AS total_requests,
COUNT(DISTINCT s.session_id) AS completed_sessions,
AVG(r.rating) AS avg_rating
FROM categories c
JOIN skills sk ON c.category_id = sk.category_id
JOIN exchange_requests e ON sk.skill_id = e.requested_skill_id
LEFT JOIN sessions s ON e.request_id = s.request_id
AND s.session_status = 'Completed'
LEFT JOIN reviews r ON e.sender_id = r.reviewed_user_id
GROUP BY c.category_name
ORDER BY completed_sessions DESC;


--8)QUESTION
--IDENTIFY USERS WHO HAVE RECEIVED NOTIFICATIONS BUT NOT HAVE MARKED ANY OF THEIR NOTIFICATIONS READ
--ANS
SELECT u.user_id ,u.name FROM users u JOIN notifications n on u.user_id=n.user_id
GROUP BY u.user_id,u.name HAVING COUNT(*) = COUNT(*) FILTER (WHERE n.is_read=FALSE);


--9)FIND PAIRS OF USERS WHERE BOTH USERS HAVE TAUGHT A SKILL TO EACH OTHER?
--ANS
SELECT DISTINCT
a.user_id AS user1,
b.user_id AS user2
FROM user_skills a
JOIN user_skills b
ON a.skill_type = b.skill_type
WHERE a.user_id < b.user_id;


--10)QUESTION
--IDENTIFY USERS WHO HAVE SENT MORE THAN ONE MESSAGE TO THE SAME PERSON BUT NEVER RECEIVED
--A REPLY FROM THAT PERSON.DISPLAY SENDER ID,RECEIVER ID,AND TOTAL MESSAGES SENT.
--ans
SELECT sender_id, receiver_id,
COUNT(*) AS total_messages
FROM messages m
GROUP BY sender_id, receiver_id
HAVING COUNT(*) > 1
AND NOT EXISTS (
    SELECT 1
    FROM messages r
    WHERE r.sender_id = m.receiver_id
    AND r.receiver_id = m.sender_id
);


--11)QUESTION
--FIND USERS WHO IS ACTIVE BUT NEVER SENT A REQUEST?
--ANS
SELECT name FROM users
WHERE status = 'Active'
AND user_id NOT IN (
    SELECT sender_id FROM exchange_requests
);

--12)QUESTION
--FIND THE MOST REQUESTED SKILL NAME AND REQUESTED COUNT ?
--ANS
SELECT s.skill_name, COUNT(*) AS total
FROM skills s
JOIN exchange_requests e
ON s.skill_id = e.requested_skill_id
GROUP BY s.skill_name
ORDER BY total DESC
LIMIT 1;


--13)QUESTION 
--HOW MANY SESSIONS COMPLETED AND CANCELLED COUNT ?
--ANS
SELECT session_status, COUNT(*)
FROM sessions
WHERE session_status IN ('Completed', 'Cancelled')
GROUP BY session_status;



--14)QUESTION
--FIND THE LOW RATED USERS WHO ARE BELOW THE RATING POINT2.5 FIND?
--ANS
SELECT reviewed_user_id, AVG(rating)
FROM reviews
GROUP BY reviewed_user_id
HAVING AVG(rating) < 2.5



--15)QUESTION 
--FIND THE SKILLS WHICH ARE NEVER REQUESTED IN THE APP?
--ANS
SELECT skill_name FROM skills
WHERE skill_id NOT IN (
    SELECT requested_skill_id
    FROM exchange_requests
);

--16)QUESTION
--FIND THE USERS WHO HAVE MORE THAN 5 UNREAD NOTIFICATIONS ?
--ANS
SELECT user_id, COUNT(*)
FROM notifications
WHERE is_read = FALSE
GROUP BY user_id
HAVING COUNT(*) > 5;


--17)QUESTION
--FIND SENDER'S CURRENT REQUEST DATE AND PREVIOUS REQUEST DATE?
--ANS
SELECT sender_id, request_date,
LAG(request_date) OVER (
    PARTITION BY sender_id
    ORDER BY request_date
) AS previous_date
FROM exchange_requests;



--18)QUESTION
--DISPLAY ALL USERS NAME AND THEIR SKILL NAME
--ANS
SELECT u.name, s.skill_name
FROM users u
JOIN user_skills us
ON u.user_id = us.user_id
JOIN skills s
ON us.skill_id = s.skill_id;


--19)QUESTION
--FIND WHICH SKILL IS NOT REQUESTED NOT EVEN IN THE EXCHANGE REQUESTS?
--ANS
SELECT skill_id, skill_name
FROM skills
EXCEPT
SELECT s.skill_id, s.skill_name
FROM skills s
JOIN exchange_requests e
ON s.skill_id = e.requested_skill_id;



 
--20)QUESTION 
--DISPLAY THE STATUS OF THE EXCHANGE REQUESTS 
--ANS
SELECT request_id,
CASE
    WHEN request_status = 'Accepted' THEN 'Success'
    WHEN request_status = 'Rejected' THEN 'Failed'
    WHEN request_status = 'Pending' THEN 'Waiting'
    ELSE 'Unknown'
END AS result
FROM exchange_requests;


--21)QUESTION 
--WHICH SKILL IS THE MOST REJECTED SKILL IN THE REQUESTS ?
--ANS
SELECT s.skill_name, COUNT(*) AS total
FROM skills s
JOIN exchange_requests e
ON s.skill_id = e.requested_skill_id
WHERE e.request_status = 'Rejected'
GROUP BY s.skill_name
ORDER BY total DESC
LIMIT 1;


--22)QUESTION
--FIND USERS WHO REGISTER  ONE ONE SKILL DISPLAY THEM WITH NAME AND EMAIL?
--ANS
SELECT u.name, s.skill_name
FROM users u
JOIN user_skills us
ON u.user_id = us.user_id
JOIN skills s
ON us.skill_id = s.skill_id
WHERE us.user_id IN (
    SELECT user_id
    FROM user_skills
    GROUP BY user_id
    HAVING COUNT(DISTINCT skill_id) = 1
);

--23)QUESTION 
--