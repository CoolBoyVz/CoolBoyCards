--Buster Blader, Flame Swordmaster
local s,id=GetID()
local CARD_BUSTER_BLADER=78193831
local CARD_FLAME_SWORDSMAN=45231177
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Summon: "Buster Blader" + "Flame Swordsman" or 1 Warrior Effect Monster
	if Fusion and Fusion.AddProcMix then
		Fusion.AddProcMix(c,true,true,CARD_BUSTER_BLADER,s.matfilter)
	elseif aux.AddFusionProcMix then
		aux.AddFusionProcMix(c,true,true,CARD_BUSTER_BLADER,s.matfilter)
	end
	--Material check: verify if "Flame Swordsman" was used as Fusion Material
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_MATERIAL_CHECK)
	e0:SetValue(s.valcheck)
	c:RegisterEffect(e0)
	--Once per turn (Quick Effect): target 1 Effect Monster in opponent's field or GY with the same Attribute as a monster in your field or GY; equip it (+300 ATK)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
	e1:SetCountLimit(1)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	e1:SetLabelObject(e0)
	c:RegisterEffect(e1)
	--When this card destroys an opponent's monster by battle: inflict damage equal to its original ATK
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetCondition(aux.bdocon)
	e2:SetTarget(s.damtg)
	e2:SetOperation(s.damop)
	c:RegisterEffect(e2)
end
s.material_setcode={BUSTER_BLADER_SET}
s.listed_names={CARD_BUSTER_BLADER,CARD_FLAME_SWORDSMAN}

function s.matfilter(c,fc,sumtype,tp)
	return c:IsCode(CARD_FLAME_SWORDSMAN)
		or (c:IsRace(RACE_WARRIOR,fc,sumtype,tp) and c:IsType(TYPE_EFFECT,fc,sumtype,tp))
end

--Check if "Flame Swordsman" was used as Fusion Material
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g and g:IsExists(Card.IsCode,1,nil,CARD_FLAME_SWORDSMAN) then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
end

--Check if you have a monster on your field or GY with the same Attribute
function s.myfilter(c,att)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsType(TYPE_MONSTER) and c:IsAttribute(att)
end
function s.eqfilter(c,tp)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
		and c:IsType(TYPE_EFFECT)
		and not c:IsForbidden()
		and Duel.IsExistingMatchingCard(s.myfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil,c:GetAttribute())
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and (chkc:IsLocation(LOCATION_MZONE) or chkc:IsLocation(LOCATION_GRAVE)) and s.eqfilter(chkc,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.eqfilter,tp,0,LOCATION_MZONE|LOCATION_GRAVE,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectTarget(tp,s.eqfilter,tp,0,LOCATION_MZONE|LOCATION_GRAVE,1,1,nil,tp)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	--If "Flame Swordsman" was used as Fusion Material, opponent cannot respond
	if e:GetLabelObject():GetLabel()==1 then
		Duel.SetChainLimit(s.chainlm)
	end
end
function s.chainlm(e,rp,tp)
	return tp==rp
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and (tc:IsFaceup() or tc:IsLocation(LOCATION_GRAVE))
		and c:IsRelateToEffect(e) and c:IsFaceup()
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		if not Duel.Equip(tp,tc,c,true) then return end
		--Equip limit
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		e1:SetValue(s.eqlimit)
		tc:RegisterEffect(e1)
		--Equipped monster gives this card 300 ATK
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(300)
		e2:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
function s.eqlimit(e,c)
	return c==e:GetOwner()
end

--Effect 2: Inflict damage equal to the destroyed monster's original ATK
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local bc=e:GetHandler():GetBattleTarget()
	local dam=bc:GetBaseAttack()
	if dam<0 then dam=0 end
	Duel.SetTargetPlayer(1-tp)
	Duel.SetTargetParam(dam)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Damage(p,d,REASON_EFFECT)
end