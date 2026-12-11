javac -cp "WEB-INF/lib/FrontServletController.jar:WEB-INF/lib/servlet-api.jar" -d WEB-INF/classes $(find src -name "*.java")
jar -cvf InfoPatien.war WEB-INF/
cp InfoPatien.war /home/harena/Documents/ITU/S4/tomcat10/webapps/


voir erreur : 
tail -f catalina.out
grep -B 30 "CoyoteAdapter.service" catalina.out | tail -50

Pour voir l'erreur lors du demarrage 
cat localhost.2026-10-15.log


jar -tf FrontServletController.jar


mvn clean package
cp target/InfoPatien.war /home/harena//Documents/ITU/S5/tomcat10/webapps



pour voir ce qui se passe en temps reel:
cd ~/Documents/ITU/S5/tomcat10/logs
tail -f catalina.out


mvn clean package

rm -rf ~/Documents/ITU/S5/tomcat10/webapps/InfoPatien
rm -rf ~/Documents/ITU/S5/tomcat10/work/Catalina/localhost/InfoPatien
cp target/InfoPatien.war ~/Documents/ITU/S5/tomcat10/webapps/


php regenerer.php $(ls /usr/local/cdn/patient)