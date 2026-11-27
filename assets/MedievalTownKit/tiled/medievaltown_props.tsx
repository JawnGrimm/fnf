<?xml version="1.0" encoding="UTF-8"?>
<tileset version="1.10" tiledversion="1.11.0" name="medievaltown_props" tilewidth="96" tileheight="144" tilecount="64" columns="32">
  <tileoffset x="0" y="0"/>
  <image source="../tiles/medievaltown_props.png" width="3072" height="288"/>
  <tile id="0">
    <properties>
      <property name="name" value="barrels"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="cover"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="16.3,9.6 -19.0,9.6 -19.0,-8.1 16.3,-8.1"/></object>
    </objectgroup>
  </tile>
  <tile id="1">
    <properties>
      <property name="name" value="barricade_x"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="cover,destructible,state:ok,low"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="29.7,8.7 -15.6,8.7 -15.6,-13.9 29.7,-13.9"/></object>
    </objectgroup>
  </tile>
  <tile id="2">
    <properties>
      <property name="name" value="barricade_x_broken"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="cover,destructible,state:broken"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="11.5,15.3 -33.7,15.3 -33.7,-7.3 11.5,-7.3"/></object>
    </objectgroup>
  </tile>
  <tile id="3">
    <properties>
      <property name="name" value="barricade_x_hit"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="cover,destructible,state:hit,low"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="23.1,12.0 -22.1,12.0 -22.1,-10.6 23.1,-10.6"/></object>
    </objectgroup>
  </tile>
  <tile id="4">
    <properties>
      <property name="name" value="bench_se"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value=""/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="17.4,8.7 -17.4,8.7 -17.4,-8.7 17.4,-8.7"/></object>
    </objectgroup>
  </tile>
  <tile id="5">
    <properties>
      <property name="name" value="bench_sw"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value=""/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="17.4,8.7 -17.4,8.7 -17.4,-8.7 17.4,-8.7"/></object>
    </objectgroup>
  </tile>
  <tile id="6">
    <properties>
      <property name="name" value="bush"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value=""/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="14.0,7.7 -16.1,7.7 -16.1,-7.3 14.0,-7.3"/></object>
    </objectgroup>
  </tile>
  <tile id="7">
    <properties>
      <property name="name" value="chest_broken"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="loot,state:broken"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="10.0,8.8 -17.5,8.8 -17.5,-4.9 10.0,-4.9"/></object>
    </objectgroup>
  </tile>
  <tile id="8">
    <properties>
      <property name="name" value="chest_locked"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="loot,interactive,destructible,state:locked"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="13.7,7.0 -14.0,7.0 -14.0,-6.8 13.7,-6.8"/></object>
    </objectgroup>
  </tile>
  <tile id="9">
    <properties>
      <property name="name" value="chest_open"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="loot,state:open"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="13.7,7.0 -14.0,7.0 -14.0,-6.8 13.7,-6.8"/></object>
    </objectgroup>
    <animation>
      <frame tileid="9" duration="160"/>
      <frame tileid="10" duration="160"/>
      <frame tileid="11" duration="160"/>
      <frame tileid="12" duration="160"/>
    </animation>
  </tile>
  <tile id="13">
    <properties>
      <property name="name" value="crate"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="cover,destructible"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="11.9,5.9 -11.9,5.9 -11.9,-5.9 11.9,-5.9"/></object>
    </objectgroup>
  </tile>
  <tile id="14">
    <properties>
      <property name="name" value="fence_corner_n"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="low,wall"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="0.0,0.0 -24.0,0.0 -24.0,-12.0 0.0,-12.0"/></object>
    </objectgroup>
  </tile>
  <tile id="15">
    <properties>
      <property name="name" value="fence_x"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="low,wall"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="22.6,11.3 -22.6,11.3 -22.6,-11.3 22.6,-11.3"/></object>
    </objectgroup>
  </tile>
  <tile id="16">
    <properties>
      <property name="name" value="fence_y"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="low,wall"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="22.6,11.3 -22.6,11.3 -22.6,-11.3 22.6,-11.3"/></object>
    </objectgroup>
  </tile>
  <tile id="17">
    <properties>
      <property name="name" value="grave_stone"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="cover,low"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="4.8,14.4 -28.7,14.4 -28.7,-2.4 4.8,-2.4"/></object>
    </objectgroup>
  </tile>
  <tile id="18">
    <properties>
      <property name="name" value="haystack"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value=""/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="21.9,11.0 -21.9,11.0 -21.9,-11.0 21.9,-11.0"/></object>
    </objectgroup>
  </tile>
  <tile id="19">
    <properties>
      <property name="name" value="item_coin"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="false"/>
      <property name="tags" value="pickup"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <animation>
      <frame tileid="19" duration="110"/>
      <frame tileid="20" duration="110"/>
      <frame tileid="21" duration="110"/>
      <frame tileid="22" duration="110"/>
      <frame tileid="23" duration="110"/>
      <frame tileid="24" duration="110"/>
      <frame tileid="25" duration="110"/>
      <frame tileid="26" duration="110"/>
    </animation>
  </tile>
  <tile id="32">
    <properties>
      <property name="name" value="item_key"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="false"/>
      <property name="tags" value="pickup"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <animation>
      <frame tileid="32" duration="110"/>
      <frame tileid="33" duration="110"/>
      <frame tileid="34" duration="110"/>
      <frame tileid="35" duration="110"/>
      <frame tileid="36" duration="110"/>
      <frame tileid="37" duration="110"/>
      <frame tileid="38" duration="110"/>
      <frame tileid="39" duration="110"/>
    </animation>
  </tile>
  <tile id="40">
    <properties>
      <property name="name" value="item_potion_health"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="false"/>
      <property name="tags" value="pickup"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <animation>
      <frame tileid="40" duration="110"/>
      <frame tileid="41" duration="110"/>
      <frame tileid="42" duration="110"/>
      <frame tileid="43" duration="110"/>
      <frame tileid="44" duration="110"/>
      <frame tileid="45" duration="110"/>
      <frame tileid="46" duration="110"/>
      <frame tileid="47" duration="110"/>
    </animation>
  </tile>
  <tile id="48">
    <properties>
      <property name="name" value="lamp_post"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="light"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="7.8,3.9 -7.8,3.9 -7.8,-3.9 7.8,-3.9"/></object>
    </objectgroup>
    <animation>
      <frame tileid="48" duration="150"/>
      <frame tileid="49" duration="150"/>
      <frame tileid="50" duration="150"/>
      <frame tileid="51" duration="150"/>
    </animation>
  </tile>
  <tile id="52">
    <properties>
      <property name="name" value="rocks"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value=""/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="18.7,9.3 -11.5,9.3 -11.5,-5.8 18.7,-5.8"/></object>
    </objectgroup>
  </tile>
  <tile id="53">
    <properties>
      <property name="name" value="signpost"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value=""/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="7.6,6.0 -7.6,6.0 -7.6,-1.5 7.6,-1.5"/></object>
    </objectgroup>
  </tile>
  <tile id="54">
    <properties>
      <property name="name" value="torch_post"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="light"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="5.7,2.8 -5.7,2.8 -5.7,-2.8 5.7,-2.8"/></object>
    </objectgroup>
    <animation>
      <frame tileid="54" duration="130"/>
      <frame tileid="55" duration="130"/>
      <frame tileid="56" duration="130"/>
      <frame tileid="57" duration="130"/>
    </animation>
  </tile>
  <tile id="58">
    <properties>
      <property name="name" value="tree_oak"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="solid"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="20.4,10.2 -20.4,10.2 -20.4,-10.2 20.4,-10.2"/></object>
    </objectgroup>
  </tile>
  <tile id="59">
    <properties>
      <property name="name" value="tree_pine"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="solid"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="18.1,9.1 -18.1,9.1 -18.1,-9.1 18.1,-9.1"/></object>
    </objectgroup>
  </tile>
  <tile id="60">
    <properties>
      <property name="name" value="well"/>
      <property name="kind" value="prop"/>
      <property name="solid" type="bool" value="true"/>
      <property name="tags" value="interactive"/>
      <property name="footprint" type="int" value="1"/>
    </properties>
    <objectgroup draworder="index" id="2">
      <object id="1" x="48" y="120"><polygon points="20.5,10.3 -19.4,10.3 -19.4,-9.7 20.5,-9.7"/></object>
    </objectgroup>
  </tile>
</tileset>
