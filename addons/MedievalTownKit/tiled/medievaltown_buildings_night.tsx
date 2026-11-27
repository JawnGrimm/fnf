<?xml version="1.0" encoding="UTF-8"?>
<tileset version="1.10" tiledversion="1.11.0" name="medievaltown_buildings_night" tilewidth="224" tileheight="336" tilecount="24" columns="24">
  <tileoffset x="-64" y="48"/>
  <image source="../tiles/medievaltown_buildings_night.png" width="5376" height="336"/>
  <tile id="0">
    <properties>
      <property name="name" value="bld_house2_dark"/>
      <property name="kind" value="block"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="night"/>
      <property name="footprint" type="int" value="2"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="112" y="288"><polygon points="88.32000000000001,24 0,68.16 -88.32000000000001,24 0,-20.160000000000004"/></object>
    </objectgroup>
    <animation>
      <frame tileid="0" duration="160"/>
      <frame tileid="1" duration="160"/>
      <frame tileid="2" duration="160"/>
      <frame tileid="3" duration="160"/>
      <frame tileid="4" duration="160"/>
      <frame tileid="5" duration="160"/>
    </animation>
  </tile>
</tileset>
