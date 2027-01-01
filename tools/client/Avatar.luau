--!strict
-- ~ nekokit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    NekoKit
--  -----uu-----uu---- github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Puts the parts of an avatar in their places by calculation, for figures that were never in the world: a giant, a
-- statue, a poster, a ViewportFrame. A fresh avatar from CreateHumanoidModelFromUserIdAsync can have its hair and hats many
-- studs away from the head, because nothing has moved the parts together yet. Do this first, then scale, then anchor.
--
--	local model = Players:CreateHumanoidModelFromUserIdAsync(userId)
--	local lost = Avatar.assemble(model)      -- names of what has no place, an empty list is good
--	model:ScaleTo(8)
--	Avatar.freeze(model)
--	model.Parent = workspace
--
-- The neck can come without a working joint too. Body parts are put together by the attachments that have the same name on both
-- ("NeckRigAttachment" on the head and on the chest), from the middle outwards. Joints do the rest, then come the hats.
--
-- Test it with several real avatars: a blocky one, a modern one, and one that wears hair. A bald one looks right with and without it.

local Avatar = {}

type Link = { from: BasePart, to: BasePart, at: CFrame }

-- Every joint in both directions: where `to` stands, seen from `from`
local function links(model: Model): { Link }
	local found: { Link } = {}
	local function add(a: Instance?, b: Instance?, at: CFrame)
		if
			a
			and b
			and a:IsA("BasePart")
			and b:IsA("BasePart")
			and a:IsDescendantOf(model)
			and b:IsDescendantOf(model)
		then
			table.insert(found, { from = a, to = b, at = at })
			table.insert(found, { from = b, to = a, at = at:Inverse() })
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("Weld") then
			add(d.Part0, d.Part1, d.C0 * d.C1:Inverse())
		elseif d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			add(d.Attachment0.Parent, d.Attachment1.Parent, d.Attachment0.CFrame * d.Attachment1.CFrame:Inverse())
		end
	end
	return found
end

-- Moves everything to where the joints want it. The root stays where it is.
function Avatar.assemble(model: Model): { string }
	local root = (
		model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
	) :: BasePart?
	assert(root, "no HumanoidRootPart, no Torso, no PrimaryPart")
	local all = links(model)
	local done: { [Instance]: boolean } = { [root] = true }
	local function follow()
		local again = true
		while again do
			again = false
			for _, link in all do
				if done[link.from] and not done[link.to] then
					link.to.CFrame = link.from.CFrame * link.at
					done[link.to] = true
					again = true
				end
			end
		end
	end
	-- the body: a rig attachment with the same name on a part that stands and on one that doesn't
	local function rig(): boolean
		local spots: { [string]: Attachment } = {}
		for part in done do
			if part.Parent == model then
				for _, a in part:GetChildren() do
					if a:IsA("Attachment") and a.Name:match("RigAttachment$") then
						spots[a.Name] = a
					end
				end
			end
		end
		local moved = false
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and not done[part] then
				for _, a in part:GetChildren() do
					local spot = if a:IsA("Attachment") then spots[a.Name] else nil
					if spot then
						part.CFrame = (spot.Parent :: BasePart).CFrame
							* spot.CFrame
							* (a :: Attachment).CFrame:Inverse()
						done[part] = true
						moved = true
						break
					end
				end
			end
		end
		return moved
	end
	repeat
		local more = rig()
		if not more then
			follow() -- only when the attachments have nothing left to say: a broken joint must not win
			more = rig()
		end
	until not more
	-- hats and hair: the attachment in the handle sits on the one with the same name on the body
	local body: { [string]: Attachment } = {}
	for part in done do
		if part.Parent == model then
			for _, a in part:GetChildren() do
				if a:IsA("Attachment") then
					body[a.Name] = a
				end
			end
		end
	end
	for _, thing in model:GetChildren() do
		local handle = if thing:IsA("Accoutrement") then thing:FindFirstChild("Handle") else nil
		if handle and handle:IsA("BasePart") and not done[handle] then
			for _, a in handle:GetChildren() do
				local spot = if a:IsA("Attachment") then body[a.Name] else nil
				if spot then
					handle.CFrame = (spot.Parent :: BasePart).CFrame * spot.CFrame * (a :: Attachment).CFrame:Inverse()
					done[handle] = true
					break
				end
			end
		end
	end
	follow()
	local lost: { string } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and not done[d] then
			table.insert(lost, d:GetFullName())
		end
	end
	return lost
end

-- Stands still and is in nobody's way
function Avatar.freeze(model: Model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		end
	end
end

return Avatar
